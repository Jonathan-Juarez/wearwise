import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/bottom_sheet_format.dart';
import '../../../../core/widgets/button_format.dart';
import '../../../../core/widgets/dialog_format.dart';
import '../../../app_state/app_state_riverpod.dart';
import '../../../plan/presentation/widgets/garment_figure.dart';
import '../../domain/garment.dart';
import '../../domain/garment_vision_ai.dart';

const _palette = [
  '#111111', '#1C1C1E', '#4B5563', '#8A8F98', '#C7CCD4', '#F7F7F2',
  '#16294D', '#1E4A7A', '#3B5B8C', '#7FB2E5', '#7EA6D8', '#14532D',
  '#2E7D4F', '#7F1D1D', '#722F37', '#6E1423', '#E86A17', '#A85B2A',
  '#C2A878', '#EFE3C8', '#FFD60A',
];

Future<void> showGarmentSheet(BuildContext context, WidgetRef ref, {Garment? garment}) {
  return showBottomSheetFormat(
    context: context,
    title: garment == null ? 'Agregar prenda' : 'Editar prenda',
    builder: (ctx) => _GarmentForm(garment: garment, ref: ref),
  );
}

class _GarmentForm extends StatefulWidget {
  final Garment? garment;
  final WidgetRef ref;

  const _GarmentForm({required this.garment, required this.ref});

  @override
  State<_GarmentForm> createState() => _GarmentFormState();
}

class _GarmentFormState extends State<_GarmentForm> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  late final TextEditingController _name;
  late final TextEditingController _maxUses;
  late final TextEditingController _note;
  late String _kind;
  late String _category;
  late String _pattern;
  late String _color;
  late bool _useColor2;
  late String _color2;
  String? _photoPath;
  bool _photoChanged = false;
  String? _designMap;
  bool _designChanged = false;
  String? _visionMessage;
  late bool _isActive;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final g = widget.garment;
    _name = TextEditingController(text: g?.name ?? '');
    _maxUses = TextEditingController(text: '${g?.maxUses ?? 2}');
    _note = TextEditingController(text: g?.note ?? '');
    _kind = g?.kind ?? 'playera';
    _category = g?.category ?? 'casual';
    _pattern = g?.pattern ?? 'solido';
    _color = g?.color ?? '#1E4A7A';
    _useColor2 = g?.color2 != null;
    _color2 = g?.color2 ?? '#F7F7F2';
    _photoPath = g?.photoPath;
    _designMap = g?.designMap;
    _isActive = g?.isActive ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _maxUses.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source, maxWidth: 1200, imageQuality: 90);
      if (picked == null) return;
      final cropped = await ImageCropper().cropImage(
        sourcePath: picked.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        maxWidth: 800,
        maxHeight: 800,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Encuadrar prenda (1:1)',
            lockAspectRatio: true,
            hideBottomControls: false,
            initAspectRatio: CropAspectRatioPreset.square,
          ),
          IOSUiSettings(
            title: 'Encuadrar prenda (1:1)',
            aspectRatioLockEnabled: true,
            resetAspectRatioEnabled: false,
          ),
        ],
      );
      if (cropped == null) return;
      final docs = await getApplicationDocumentsDirectory();
      final dir = Directory('${docs.path}/garment_photos');
      if (!await dir.exists()) await dir.create(recursive: true);
      final baseName = 'g_${DateTime.now().millisecondsSinceEpoch}';
      final webpDest = '${dir.path}/$baseName.webp';
      String dest;
      final compressed = await FlutterImageCompress.compressAndGetFile(
        cropped.path,
        webpDest,
        format: CompressFormat.webp,
        quality: 82,
        minWidth: 800,
        minHeight: 800,
      );
      if (compressed != null) {
        dest = compressed.path;
      } else {
        // Fallback si el codec WebP no esta disponible en esta plataforma.
        dest = '${dir.path}/$baseName.jpg';
        await File(cropped.path).copy(dest);
      }
      final analyzed = await runGarmentVisionAi(dest);
      setState(() {
        _photoPath = dest;
        _photoChanged = true;
        if (analyzed != null) {
          _color = analyzed.color;
          _pattern = analyzed.pattern;
          _designMap = null;
          _designChanged = true;
          if (analyzed.color2 != null) {
            _useColor2 = true;
            _color2 = analyzed.color2!;
          } else {
            _useColor2 = false;
          }
          if (analyzed.isHighConfidence) {
            _kind = analyzed.detectedKind!;
            if (analyzed.detectedCategory != null) _category = analyzed.detectedCategory!;
            _visionMessage = 'Tipo, categoría y diseño detectados automáticamente desde tu foto; puedes ajustarlos.';
          } else {
            _visionMessage = 'Se aplicó el diseño y color de la foto; elige el tipo y categoría manualmente.';
          }
        }
      });
    } catch (_) {}
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final notifier = widget.ref.read(appStateProvider.notifier);
    final maxUses = int.tryParse(_maxUses.text.trim()) ?? 0;
    final g = widget.garment;
    if (g == null) {
      await notifier.addGarment(
        name: _name.text.trim(), kind: _kind, category: _category,
        color: _color, color2: _useColor2 ? _color2 : null,
        pattern: _pattern, maxUses: maxUses, note: _note.text.trim(),
        photoPath: _photoPath, designMap: _designMap, isActive: _isActive,
      );
    } else {
      await notifier.updateGarment(
        id: g.id, name: _name.text.trim(), kind: _kind, category: _category,
        color: _color, color2: _useColor2 ? _color2 : null,
        pattern: _pattern, maxUses: maxUses, note: _note.text.trim(),
        photoPath: _photoPath, updatePhoto: _photoChanged,
        designMap: _designMap, updateDesign: _designChanged, isActive: _isActive,
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _confirmDelete() async {
    final g = widget.garment;
    if (g == null) return;
    final ok = await showDialogFormat(
      context: context,
      title: 'Eliminar prenda',
      message: 'Se eliminará "${g.name}" y se quitará del plan semanal.',
      confirmLabel: 'Eliminar prenda',
      cancelLabel: 'Cancelar',
      isDanger: true,
    );
    if (ok == true && mounted) {
      await widget.ref.read(appStateProvider.notifier).deleteGarment(g.id, photoPath: g.photoPath);
      if (mounted) Navigator.of(context).pop();
    }
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6, top: 12),
    child: Text(text, style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 13)),
  );

  @override
  Widget build(BuildContext context) {
    final hasPhoto = _photoPath != null && _photoPath!.isNotEmpty;
    final previewGarment = Garment(
      id: widget.garment?.id ?? 0,
      name: _name.text.trim().isEmpty ? 'Vista previa' : _name.text.trim(),
      kind: _kind,
      category: _category,
      color: _color,
      color2: _useColor2 ? _color2 : null,
      pattern: _pattern,
      maxUses: int.tryParse(_maxUses.text.trim()) ?? 0,
    );
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                GarmentFigure(garment: previewGarment, size: 112),
                const SizedBox(height: 4),
                Text('Vista previa del ícono', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          _label('Nombre'),
          TextFormField(
            controller: _name,
            maxLength: 80,
            decoration: const InputDecoration(hintText: 'Ej. Playera azul', counterText: ''),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Ponle un nombre a la prenda.' : null,
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Tipo'),
                    DropdownButtonFormField<String>(
                      initialValue: _kind,
                      isExpanded: true,
                      items: [for (final k in garmentKinds) DropdownMenuItem(value: k, child: Text(kindLabels[k] ?? k))],
                      onChanged: (v) => setState(() => _kind = v ?? _kind),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Categoría'),
                    DropdownButtonFormField<String>(
                      initialValue: _category,
                      isExpanded: true,
                      items: [for (final c in garmentCategories) DropdownMenuItem(value: c, child: Text(categoryLabels[c] ?? c))],
                      onChanged: (v) => setState(() => _category = v ?? _category),
                    ),
                  ],
                ),
              ),
            ],
          ),
          _label('Patrón'),
          DropdownButtonFormField<String>(
            initialValue: _pattern,
            items: [for (final p in garmentPatterns) DropdownMenuItem(value: p, child: Text(patternLabels[p] ?? p))],
            onChanged: (v) => setState(() => _pattern = v ?? _pattern),
          ),
          _label('Color principal'),
          _ColorPickerRow(selected: _color, onSelected: (hex) => setState(() => _color = hex)),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            value: _useColor2,
            onChanged: (v) => setState(() => _useColor2 = v ?? false),
            title: const Text('Tiene un segundo color'),
          ),
          if (_useColor2) _ColorPickerRow(selected: _color2, onSelected: (hex) => setState(() => _color2 = hex)),
          _label('Foto real cuadrada (opcional)'),
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: AppColor.tonalBg(context),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColor.tonalBorder(context)),
            ),
            child: Text(
              'Para mejor detección: usa luz pareja sin sombras fuertes (evita falsos diseños) y coloca la prenda completa sobre un fondo liso contrastante (permite detectar el tipo).',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          if (_visionMessage != null) ...[
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _visionMessage!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColor.primary(context)),
              ),
            ),
          ],
          if (hasPhoto) ...[
            const SizedBox(height: 8),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 220),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.file(
                      File(_photoPath!),
                      fit: BoxFit.cover,
                      cacheWidth: 480,
                      errorBuilder: (_, _, _) => ColoredBox(
                        color: AppColor.tonalBg(context),
                        child: Center(
                          child: Text('Foto no disponible', style: Theme.of(context).textTheme.bodySmall),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              Expanded(
                child: ButtonFormat(
                  label: 'Galería',
                  kind: ButtonKind.secondary,
                  expand: true,
                  onPressed: () => _pickPhoto(ImageSource.gallery),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ButtonFormat(
                  label: 'Cámara',
                  kind: ButtonKind.secondary,
                  expand: true,
                  onPressed: () => _pickPhoto(ImageSource.camera),
                ),
              ),
              if (hasPhoto) ...[
                const SizedBox(width: 8),
                ButtonFormat(
                  label: 'Quitar',
                  kind: ButtonKind.text,
                  onPressed: () => setState(() {
                    _photoPath = null;
                    _photoChanged = true;
                    _designMap = null;
                    _designChanged = true;
                    _visionMessage = null;
                  }),
                ),
              ],
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Prenda activa'),
            subtitle: const Text('Si la desactivas, no aparecerá en el plan ni en sugerencias.'),
            value: _isActive,
            onChanged: (v) => setState(() => _isActive = v),
          ),
          _label('Usos antes de lavar (0 = sin contador)'),
          TextFormField(
            controller: _maxUses,
            keyboardType: TextInputType.number,
            validator: (v) {
              final n = int.tryParse(v?.trim() ?? '');
              if (n == null || n < 0 || n > 99) return 'Usa un número entre 0 y 99.';
              return null;
            },
          ),
          _label('Nota'),
          TextFormField(controller: _note, maxLength: 200, decoration: const InputDecoration(hintText: 'Combina con…', counterText: '')),
          const SizedBox(height: 16),
          ButtonFormat(
            label: widget.garment == null ? 'Agregar prenda' : 'Guardar cambios',
            loading: _saving,
            expand: true,
            onPressed: _submit,
          ),
          if (widget.garment != null) ...[
            const SizedBox(height: 8),
            ButtonFormat(
              label: 'Eliminar prenda',
              kind: ButtonKind.text,
              expand: true,
              onPressed: _confirmDelete,
            ),
          ],
        ],
      ),
    );
  }
}

class _ColorPickerRow extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelected;

  const _ColorPickerRow({required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final hex in _palette)
          GestureDetector(
            onTap: () => onSelected(hex),
            child: Container(
              width: 30, height: 30,
              decoration: BoxDecoration(
                color: AppColor.parseHex(hex),
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected.toUpperCase() == hex.toUpperCase() ? scheme.primary : scheme.onSurface.withValues(alpha: 0.2),
                  width: selected.toUpperCase() == hex.toUpperCase() ? 2.5 : 1,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
