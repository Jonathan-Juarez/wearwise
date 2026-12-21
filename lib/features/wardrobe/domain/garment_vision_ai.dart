import 'dart:collection';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

class GarmentVisionResult {
  final String color;
  final String? color2;
  final String pattern;
  final String? detectedKind;
  final String? detectedCategory;
  final double confidence; // 0..1

  const GarmentVisionResult({
    required this.color,
    this.color2,
    required this.pattern,
    this.detectedKind,
    this.detectedCategory,
    required this.confidence,
  });

  bool get isHighConfidence => confidence >= 0.55 && detectedKind != null;
}

String _toHex(int r, int g, int b) {
  final rr = r.clamp(0, 255).toRadixString(16).padLeft(2, '0');
  final gg = g.clamp(0, 255).toRadixString(16).padLeft(2, '0');
  final bb = b.clamp(0, 255).toRadixString(16).padLeft(2, '0');
  return '#$rr$gg$bb'.toUpperCase();
}

double _colorDist(int r1, int g1, int b1, int r2, int g2, int b2) {
  final dr = r1 - r2;
  final dg = g1 - g2;
  final db = b1 - b2;
  return math.sqrt(2 * dr * dr + 4 * dg * dg + 3 * db * db);
}

List<bool> _segmentForeground(Uint8List rgba, int w, int h) {
  final bgSamples = <List<int>>[];
  for (var x = 0; x < w; x += 2) {
    final top = x * 4;
    final bot = ((h - 1) * w + x) * 4;
    bgSamples.add([rgba[top], rgba[top + 1], rgba[top + 2]]);
    bgSamples.add([rgba[bot], rgba[bot + 1], rgba[bot + 2]]);
  }
  for (var y = 0; y < h; y += 2) {
    final left = (y * w) * 4;
    final right = (y * w + (w - 1)) * 4;
    bgSamples.add([rgba[left], rgba[left + 1], rgba[left + 2]]);
    bgSamples.add([rgba[right], rgba[right + 1], rgba[right + 2]]);
  }
  final bgR = bgSamples.fold<int>(0, (s, c) => s + c[0]) ~/ bgSamples.length;
  final bgG = bgSamples.fold<int>(0, (s, c) => s + c[1]) ~/ bgSamples.length;
  final bgB = bgSamples.fold<int>(0, (s, c) => s + c[2]) ~/ bgSamples.length;

  final isBg = List<bool>.filled(w * h, false);
  final visited = List<bool>.filled(w * h, false);
  final queue = Queue<int>();

  void enqueueIfBg(int x, int y) {
    if (x < 0 || y < 0 || x >= w || y >= h) return;
    final idx = y * w + x;
    if (visited[idx]) return;
    visited[idx] = true;
    final i = idx * 4;
    if (rgba[i + 3] < 128 || _colorDist(rgba[i], rgba[i + 1], rgba[i + 2], bgR, bgG, bgB) < 88) {
      isBg[idx] = true;
      queue.add(idx);
    }
  }

  for (var x = 0; x < w; x++) {
    enqueueIfBg(x, 0);
    enqueueIfBg(x, h - 1);
  }
  for (var y = 0; y < h; y++) {
    enqueueIfBg(0, y);
    enqueueIfBg(w - 1, y);
  }

  while (queue.isNotEmpty) {
    final cur = queue.removeFirst();
    final x = cur % w;
    final y = cur ~/ w;
    enqueueIfBg(x + 1, y);
    enqueueIfBg(x - 1, y);
    enqueueIfBg(x, y + 1);
    enqueueIfBg(x, y - 1);
  }

  return List<bool>.generate(w * h, (i) => !isBg[i]);
}

// Verifica que la prenda este completa y rodeada de fondo antes de inferir el tipo.
({String? kind, String? category, double confidence}) _classifySilhouette(List<bool> fg, int w, int h) {
  var topBg = 0, botBg = 0, leftBg = 0, rightBg = 0;
  for (var x = 0; x < w; x++) {
    if (!fg[x]) topBg++;
    if (!fg[(h - 1) * w + x]) botBg++;
  }
  for (var y = 0; y < h; y++) {
    if (!fg[y * w]) leftBg++;
    if (!fg[y * w + (w - 1)]) rightBg++;
  }
  final clearEdges = [
    topBg / w > 0.65,
    botBg / w > 0.65,
    leftBg / h > 0.65,
    rightBg / h > 0.65,
  ].where((v) => v).length;

  var minX = w, maxX = -1, minY = h, maxY = -1, fgCount = 0;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      if (fg[y * w + x]) {
        fgCount++;
        if (x < minX) minX = x;
        if (x > maxX) maxX = x;
        if (y < minY) minY = y;
        if (y > maxY) maxY = y;
      }
    }
  }
  final fgRatio = fgCount / (w * h);
  if (clearEdges < 3 || maxX <= minX || maxY <= minY || fgRatio < 0.12 || fgRatio > 0.72) {
    return (kind: null, category: null, confidence: 0.3);
  }

  final bw = maxX - minX + 1;
  final bh = maxY - minY + 1;
  final aspect = bw / bh;
  final topMidY = minY + (bh * 0.28).round();
  final waistY = minY + (bh * 0.62).round();
  final lowerY = minY + (bh * 0.78).round();

  int rowSpan(int y) {
    var l = w, r = -1;
    for (var x = minX; x <= maxX; x++) {
      if (fg[y * w + x]) {
        if (x < l) l = x;
        if (x > r) r = x;
      }
    }
    return r >= l ? (r - l + 1) : 0;
  }

  var legSplitRows = 0;
  final midX = (minX + maxX) ~/ 2;
  for (var y = lowerY; y <= maxY; y++) {
    final hasLeft = [for (var x = minX; x < midX; x++) fg[y * w + x]].any((v) => v);
    final hasRight = [for (var x = midX + 1; x <= maxX; x++) fg[y * w + x]].any((v) => v);
    final gapLeft = !fg[y * w + midX] && !fg[y * w + (midX - 1).clamp(0, w - 1)];
    final gapRight = !fg[y * w + midX] && !fg[y * w + (midX + 1).clamp(0, w - 1)];
    if (hasLeft && hasRight && (gapLeft || gapRight)) legSplitRows++;
  }
  final hasLegSplit = legSplitRows >= (bh * 0.18).round();
  final upperSpan = rowSpan(topMidY.clamp(0, h - 1)) / bw;
  final waistSpan = rowSpan(waistY.clamp(0, h - 1)) / bw;

  if (aspect < 0.34) return (kind: 'corbata', category: 'iglesia', confidence: 0.72);
  if (aspect > 1.48) return (kind: 'zapatos', category: 'casual', confidence: 0.68);
  if (hasLegSplit) {
    if (aspect > 0.92) return (kind: 'shorts', category: 'dormir', confidence: 0.70);
    return (kind: 'pantalon', category: 'casual', confidence: 0.76);
  }
  if (upperSpan > 0.78 && waistSpan < 0.62) {
    return (kind: 'playera', category: 'casual', confidence: 0.74);
  }
  if (aspect >= 0.75 && aspect <= 1.32) {
    return (kind: 'sueter', category: 'casual', confidence: 0.65);
  }
  return (kind: 'playera', category: 'casual', confidence: 0.45);
}

// Filtro high-pass (L - blur local 5x5) solo sobre foreground para evitar halos de borde.
Float32List _highPassLuma(Uint8List rgba, List<bool> fg, int w, int h) {
  final luma = Float32List(w * h);
  for (var i = 0; i < w * h; i++) {
    final p = i * 4;
    luma[i] = 0.299 * rgba[p] + 0.587 * rgba[p + 1] + 0.114 * rgba[p + 2];
  }
  final hp = Float32List(w * h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final idx = y * w + x;
      if (!fg[idx]) continue;
      var sum = 0.0;
      var cnt = 0;
      for (var dy = -2; dy <= 2; dy++) {
        final ny = y + dy;
        if (ny < 0 || ny >= h) continue;
        for (var dx = -2; dx <= 2; dx++) {
          final nx = x + dx;
          if (nx < 0 || nx >= w) continue;
          final nIdx = ny * w + nx;
          if (!fg[nIdx]) continue;
          sum += luma[nIdx];
          cnt++;
        }
      }
      if (cnt > 0) hp[idx] = luma[idx] - (sum / cnt);
    }
  }
  return hp;
}

// Analiza orientacion real de gradientes (atan2) solo sobre trazos nitidos high-pass.
({String pattern, String? strokeColor}) _analyzePatternHog({
  required Uint8List rgba,
  required List<bool> fg,
  required int w,
  required int h,
  required int mr,
  required int mg,
  required int mb,
}) {
  final hp = _highPassLuma(rgba, fg, w, h);
  var e0 = 0.0, e90 = 0.0, e45 = 0.0, e135 = 0.0;
  var strongPixels = 0;
  var fgInner = 0;
  var secR = 0, secG = 0, secB = 0, secCnt = 0;

  bool isInterior(int x, int y) {
    for (var dy = -2; dy <= 2; dy++) {
      for (var dx = -2; dx <= 2; dx++) {
        if (!fg[(y + dy) * w + (x + dx)]) return false;
      }
    }
    return true;
  }

  final mags = <double>[];
  final gradData = <({int idx, double gx, double gy, double mag})>[];

  for (var y = 3; y < h - 3; y++) {
    for (var x = 3; x < w - 3; x++) {
      final idx = y * w + x;
      if (!isInterior(x, y)) continue;
      fgInner++;

      final gx = hp[idx + 1] - hp[idx - 1];
      final gy = hp[idx + w] - hp[idx - w];
      final mag = math.sqrt(gx * gx + gy * gy);
      if (mag > 0) mags.add(mag);
      gradData.add((idx: idx, gx: gx, gy: gy, mag: mag));

      final p = idx * 4;
      if (hp[idx].abs() >= 10 && _colorDist(rgba[p], rgba[p + 1], rgba[p + 2], mr, mg, mb) >= 110) {
        secR += rgba[p];
        secG += rgba[p + 1];
        secB += rgba[p + 2];
        secCnt++;
      }
    }
  }

  if (fgInner == 0 || mags.isEmpty) {
    return (pattern: 'solido', strokeColor: null);
  }
  mags.sort();
  final p90 = mags[(mags.length * 0.90).floor().clamp(0, mags.length - 1)];
  if (p90 < 9.0) {
    return (pattern: 'solido', strokeColor: null);
  }
  final adaptiveThreshold = math.max(8.0, p90 * 0.55);

  for (final g in gradData) {
    if (g.mag < adaptiveThreshold) continue;
    strongPixels++;
    var deg = (math.atan2(g.gy, g.gx) * 180 / math.pi) + 90.0;
    deg = ((deg % 180) + 180) % 180;
    if (deg >= 22.5 && deg < 67.5) {
      e45 += g.mag;
    } else if (deg >= 112.5 && deg < 157.5) {
      e135 += g.mag;
    } else if (deg >= 67.5 && deg < 112.5) {
      e90 += g.mag;
    } else {
      e0 += g.mag;
    }
  }

  if (strongPixels / fgInner < 0.04) {
    return (pattern: 'solido', strokeColor: null);
  }

  final total = e0 + e90 + e45 + e135;
  final diagRatio = (e45 + e135) / total;
  final hvRatio = (e0 + e90) / total;
  final strokeHex = secCnt >= 6 ? _toHex(secR ~/ secCnt, secG ~/ secCnt, secB ~/ secCnt) : null;

  if (diagRatio >= 0.48 && e45 > total * 0.14 && e135 > total * 0.14) {
    return (pattern: 'rombos', strokeColor: strokeHex);
  }
  if (hvRatio >= 0.58 && e0 > total * 0.2 && e90 > total * 0.2) {
    return (pattern: 'cuadritos', strokeColor: strokeHex);
  }
  if (e0 > total * 0.55 || e90 > total * 0.55) {
    return (pattern: 'linea', strokeColor: strokeHex);
  }
  if (strongPixels / fgInner < 0.11) {
    return (pattern: 'logo', strokeColor: strokeHex);
  }
  return (pattern: 'diseno', strokeColor: strokeHex);
}

// Pipeline de vision local anti-sombras orientado a trazos vectoriales nitidos.
GarmentVisionResult analyzeGarmentRgba({
  required Uint8List rgba,
  required int width,
  required int height,
}) {
  final fg = _segmentForeground(rgba, width, height);
  final sil = _classifySilhouette(fg, width, height);

  final bins = <int, ({int count, int rSum, int gSum, int bSum})>{};
  var totalSamples = 0;
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final idx = y * width + x;
      if (!fg[idx]) continue;
      final i = idx * 4;
      if (rgba[i + 3] < 128) continue;
      final r = rgba[i], g = rgba[i + 1], b = rgba[i + 2];
      final key = ((r ~/ 24) << 16) | ((g ~/ 24) << 8) | (b ~/ 24);
      final prev = bins[key];
      bins[key] = prev == null
          ? (count: 1, rSum: r, gSum: g, bSum: b)
          : (count: prev.count + 1, rSum: prev.rSum + r, gSum: prev.gSum + g, bSum: prev.bSum + b);
      totalSamples++;
    }
  }

  if (totalSamples == 0 || bins.isEmpty) {
    return const GarmentVisionResult(color: '#1E4A7A', pattern: 'solido', confidence: 0.1);
  }

  final sorted = bins.entries.toList()..sort((a, b) => b.value.count.compareTo(a.value.count));
  final main = sorted.first.value;
  final mr = main.rSum ~/ main.count;
  final mg = main.gSum ~/ main.count;
  final mb = main.bSum ~/ main.count;
  final primaryHex = _toHex(mr, mg, mb);

  final hog = _analyzePatternHog(
    rgba: rgba, fg: fg, w: width, h: height, mr: mr, mg: mg, mb: mb,
  );

  return GarmentVisionResult(
    color: primaryHex,
    color2: hog.pattern == 'solido' ? null : hog.strokeColor,
    pattern: hog.pattern,
    detectedKind: sil.kind,
    detectedCategory: sil.category,
    confidence: sil.confidence,
  );
}

Future<GarmentVisionResult?> runGarmentVisionAi(String filePath) async {
  try {
    final bytes = await File(filePath).readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 128, targetHeight: 128);
    final frame = await codec.getNextFrame();
    final data = await frame.image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final w = frame.image.width;
    final h = frame.image.height;
    frame.image.dispose();
    codec.dispose();
    if (data == null) return null;
    return analyzeGarmentRgba(rgba: data.buffer.asUint8List(), width: w, height: h);
  } catch (_) {
    return null;
  }
}
