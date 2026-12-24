import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../database/app_database.dart';
import '../result/result.dart';

// Respaldo local exportable e importable en ZIP (SQLite + fotos).
class BackupService {
  BackupService._();
  static final instance = BackupService._();

  static const _requiredTables = [
    'periods',
    'garments',
    'plan_slots',
    'wear_marks',
    'laundry_events',
    'settings',
  ];

  static const _sqliteHeader = 'SQLite format 3\x00';

  Future<File?> _findDatabaseFile() async {
    final docs = await getApplicationDocumentsDirectory();
    final candidates = [
      p.join(docs.path, 'wearwise.sqlite'),
      p.join(docs.path, 'wearwise.db'),
      p.join(docs.path, 'databases', 'wearwise.sqlite'),
    ];
    for (final path in candidates) {
      final f = File(path);
      if (await f.exists()) return f;
    }
    return null;
  }

  Future<Directory> _photosDir() async {
    final docs = await getApplicationDocumentsDirectory();
    return Directory(p.join(docs.path, 'garment_photos'));
  }

  String _timestamp() {
    final n = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${n.year}${two(n.month)}${two(n.day)}_${two(n.hour)}${two(n.minute)}';
  }

  // Exporta SQLite y fotos internas en un archivo ZIP mediante el selector nativo.
  Future<Result<String?>> exportBackup(AppDatabase db) async {
    try {
      await db.checkpointWal();
      final dbFile = await _findDatabaseFile();
      if (dbFile == null || !await dbFile.exists()) {
        return const Err('No se encontró la base de datos local para respaldar.');
      }

      final dbBytes = await dbFile.readAsBytes();
      final archive = Archive();
      archive.addFile(ArchiveFile('app.db', dbBytes.length, dbBytes));

      final photos = await _photosDir();
      if (await photos.exists()) {
        await for (final entity in photos.list(followLinks: false)) {
          if (entity is! File) continue;
          final name = p.basename(entity.path);
          if (name.isEmpty || name == '.' || name == '..') continue;
          final bytes = await entity.readAsBytes();
          archive.addFile(ArchiveFile('media/$name', bytes.length, bytes));
        }
      }

      final zipBytes = await Isolate.run(() => Uint8List.fromList(ZipEncoder().encode(archive)));
      final fileName = 'wearwise_respaldo_${_timestamp()}.zip';
      final savedUri = await FilePicker.saveFile(
        dialogTitle: 'Guardar respaldo de Wearwise',
        fileName: fileName,
        bytes: zipBytes,
      );
      if (savedUri == null) return const Ok(null);

      // Fallback de escritorio cuando saveFile retorna ruta de archivo sin escribir bytes.
      if (savedUri.scheme == 'file') {
        final outFile = File.fromUri(savedUri);
        if (!await outFile.exists() || await outFile.length() == 0) {
          await outFile.writeAsBytes(zipBytes, flush: true);
        }
      }
      return Ok(savedUri.toString());
    } catch (_) {
      return const Err('No se pudo exportar el respaldo local.');
    }
  }

  // Valida en 3 capas y restaura SQLite y fotos desde un ZIP seleccionado.
  Future<Result<bool?>> importBackup({
    required Future<void> Function() closeActiveDb,
    required Future<void> Function(String photosDirPath) onDatabaseReplaced,
  }) async {
    try {
      final pickedFiles = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['zip'],
      );
      if (pickedFiles.isEmpty) return const Ok(null);

      final pickedFile = pickedFiles.first;
      final Uint8List zipBytes;
      if (pickedFile.path != null) {
        zipBytes = await File(pickedFile.path!).readAsBytes();
      } else {
        return const Err('No se pudo leer el archivo seleccionado.');
      }

      final archive = await Isolate.run(() => ZipDecoder().decodeBytes(zipBytes));

      // Capa 1: verificar presencia de app.db.
      final dbEntry = archive.files.where((f) => f.isFile && f.name == 'app.db').firstOrNull;
      if (dbEntry == null) {
        return const Err('El respaldo no contiene la base de datos (app.db).');
      }
      final dbBytes = Uint8List.fromList(dbEntry.content as List<int>);

      // Capa 2: verificar firma binaria SQLite.
      if (dbBytes.length < 16 || latin1.decode(dbBytes.sublist(0, 16)) != _sqliteHeader) {
        return const Err('El archivo app.db dentro del respaldo no es una base SQLite válida.');
      }

      // Capa 3: verificar tablas requeridas en un archivo temporal.
      final tmpDir = await getTemporaryDirectory();
      final tmpDbFile = File(p.join(tmpDir.path, 'verify_wearwise_${DateTime.now().millisecondsSinceEpoch}.sqlite'));
      try {
        await tmpDbFile.writeAsBytes(dbBytes, flush: true);
        final probe = AppDatabase(NativeDatabase(tmpDbFile));
        try {
          final tables = await probe.readTableNames();
          final valid = _requiredTables.every(tables.contains);
          if (!valid) {
            return const Err('El respaldo no tiene el esquema esperado de Wearwise.');
          }
        } finally {
          await probe.close();
        }
      } finally {
        if (await tmpDbFile.exists()) await tmpDbFile.delete();
      }

      final targetDb = await _findDatabaseFile() ??
          File(p.join((await getApplicationDocumentsDirectory()).path, 'wearwise.sqlite'));

      await closeActiveDb();
      // Eliminar archivos auxiliares WAL/SHM previos para evitar inconsistencias.
      for (final suffix in const ['-wal', '-shm']) {
        final aux = File('${targetDb.path}$suffix');
        if (await aux.exists()) await aux.delete();
      }
      await targetDb.writeAsBytes(dbBytes, flush: true);

      // Extraccion segura anti Zip Slip usando p.basename.
      final photos = await _photosDir();
      if (!await photos.exists()) await photos.create(recursive: true);
      for (final file in archive.files) {
        if (!file.isFile || !file.name.startsWith('media/')) continue;
        final safeName = p.basename(file.name);
        if (safeName.isEmpty || safeName == '.' || safeName == '..') continue;
        final outFile = File(p.join(photos.path, safeName));
        await outFile.writeAsBytes(file.content as List<int>, flush: true);
      }

      await onDatabaseReplaced(photos.path);
      return const Ok(true);
    } catch (_) {
      return const Err('No se pudo importar el respaldo. Verifica que el archivo ZIP sea válido.');
    }
  }
}
