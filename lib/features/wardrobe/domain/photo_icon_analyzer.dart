import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

class PhotoIconResult {
  final String color;
  final String? color2;
  final String pattern;

  const PhotoIconResult({required this.color, this.color2, required this.pattern});
}

String _toHex(int r, int g, int b) {
  final rr = r.clamp(0, 255).toRadixString(16).padLeft(2, '0');
  final gg = g.clamp(0, 255).toRadixString(16).padLeft(2, '0');
  final bb = b.clamp(0, 255).toRadixString(16).padLeft(2, '0');
  return '#$rr$gg$bb'.toUpperCase();
}

double _rgbDist(int r1, int g1, int b1, int r2, int g2, int b2) {
  final dr = r1 - r2;
  final dg = g1 - g2;
  final db = b1 - b2;
  return math.sqrt(dr * dr + dg * dg + db * db);
}

// Analiza pixeles RGBA del centro de la prenda para sugerir color y patron.
PhotoIconResult analyzeRgbaPixels({
  required Uint8List rgba,
  required int width,
  required int height,
}) {
  final marginX = (width * 0.2).round();
  final marginY = (height * 0.2).round();
  final bins = <int, ({int count, int rSum, int gSum, int bSum})>{};
  var totalSamples = 0;

  // Cuantizar colores en bloques de 24 para agrupar tonos cercanos.
  for (var y = marginY; y < height - marginY; y++) {
    for (var x = marginX; x < width - marginX; x++) {
      final i = (y * width + x) * 4;
      if (i + 3 >= rgba.length || rgba[i + 3] < 128) continue;
      final r = rgba[i];
      final g = rgba[i + 1];
      final b = rgba[i + 2];
      final key = ((r ~/ 24) << 16) | ((g ~/ 24) << 8) | (b ~/ 24);
      final prev = bins[key];
      bins[key] = prev == null
          ? (count: 1, rSum: r, gSum: g, bSum: b)
          : (count: prev.count + 1, rSum: prev.rSum + r, gSum: prev.gSum + g, bSum: prev.bSum + b);
      totalSamples++;
    }
  }

  if (totalSamples == 0 || bins.isEmpty) {
    return const PhotoIconResult(color: '#1E4A7A', pattern: 'solido');
  }

  final sorted = bins.entries.toList()..sort((a, b) => b.value.count.compareTo(a.value.count));
  final main = sorted.first.value;
  final mr = main.rSum ~/ main.count;
  final mg = main.gSum ~/ main.count;
  final mb = main.bSum ~/ main.count;
  final primaryHex = _toHex(mr, mg, mb);

  String? secondaryHex;
  var secRatio = 0.0;
  var secR = 0, secG = 0, secB = 0;
  for (final entry in sorted.skip(1)) {
    final v = entry.value;
    final vr = v.rSum ~/ v.count;
    final vg = v.gSum ~/ v.count;
    final vb = v.bSum ~/ v.count;
    final ratio = v.count / totalSamples;
    if (ratio >= 0.14 && _rgbDist(mr, mg, mb, vr, vg, vb) >= 70) {
      secondaryHex = _toHex(vr, vg, vb);
      secRatio = ratio;
      secR = vr;
      secG = vg;
      secB = vb;
      break;
    }
  }

  if (secondaryHex == null) {
    return PhotoIconResult(color: primaryHex, pattern: 'solido');
  }

  // Heuristica simple de distribucion espacial del color secundario.
  var leftCount = 0;
  var rightCount = 0;
  var transitions = 0;
  final midX = width ~/ 2;
  for (var y = marginY; y < height - marginY; y++) {
    var prevIsSec = false;
    for (var x = marginX; x < width - marginX; x++) {
      final i = (y * width + x) * 4;
      if (i + 3 >= rgba.length || rgba[i + 3] < 128) continue;
      final isSec = _rgbDist(rgba[i], rgba[i + 1], rgba[i + 2], secR, secG, secB) < 60;
      if (isSec) {
        if (x < midX) {
          leftCount++;
        } else {
          rightCount++;
        }
      }
      if (x > marginX && isSec != prevIsSec) transitions++;
      prevIsSec = isSec;
    }
  }

  final secTotal = leftCount + rightCount;
  String pattern;
  if (secRatio >= 0.32 && secTotal > 0 && (leftCount / secTotal > 0.78 || rightCount / secTotal > 0.78)) {
    pattern = 'dos_tonos';
  } else if (transitions > (height - 2 * marginY) * 3.2) {
    pattern = 'cuadritos';
  } else if (secRatio < 0.24) {
    pattern = 'diseno';
  } else {
    pattern = 'linea';
  }

  return PhotoIconResult(color: primaryHex, color2: secondaryHex, pattern: pattern);
}

// Decodifica la foto real a 32x32 una sola vez para generar el icono vectorial.
Future<PhotoIconResult?> analyzeGarmentPhoto(String filePath) async {
  try {
    final bytes = await File(filePath).readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 32, targetHeight: 32);
    final frame = await codec.getNextFrame();
    final data = await frame.image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final w = frame.image.width;
    final h = frame.image.height;
    frame.image.dispose();
    codec.dispose();
    if (data == null) return null;
    return analyzeRgbaPixels(rgba: data.buffer.asUint8List(), width: w, height: h);
  } catch (_) {
    return null;
  }
}
