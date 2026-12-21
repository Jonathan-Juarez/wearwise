import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:wearwise/features/wardrobe/domain/garment_vision_ai.dart';

void main() {
  test('analyzeGarmentRgba segments background and detects solid shirt color', () {
    const size = 32;
    final rgba = Uint8List(size * size * 4);
    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        final i = (y * size + x) * 4;
        final isSleeves = y >= 6 && y <= 14 && x >= 4 && x <= 27;
        final isTorso = y >= 6 && y <= 27 && x >= 9 && x <= 22;
        if (isSleeves || isTorso) {
          rgba[i] = 22;
          rgba[i + 1] = 41;
          rgba[i + 2] = 77;
        } else {
          rgba[i] = 240;
          rgba[i + 1] = 240;
          rgba[i + 2] = 240;
        }
        rgba[i + 3] = 255;
      }
    }

    final result = analyzeGarmentRgba(rgba: rgba, width: size, height: size);
    expect(result.color, '#16294D');
    expect(result.pattern, 'solido');
    expect(result.detectedKind, 'playera');
    expect(result.confidence, greaterThanOrEqualTo(0.55));
  });

  test('analyzeGarmentRgba keeps gray shirt with smooth shadows as solido', () {
    const size = 40;
    final rgba = Uint8List(size * size * 4);
    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        final i = (y * size + x) * 4;
        // Gradiente suave de sombra sin trazos nitidos.
        final shade = (95 + (x * 45) ~/ size).clamp(0, 255);
        rgba[i] = shade;
        rgba[i + 1] = shade + 3;
        rgba[i + 2] = shade + 8;
        rgba[i + 3] = 255;
      }
    }

    final result = analyzeGarmentRgba(rgba: rgba, width: size, height: size);
    expect(result.pattern, 'solido');
    expect(result.color2, isNull);
    expect(result.detectedKind, isNull);
  });

  test('analyzeGarmentRgba detects pants with lower leg split', () {
    const size = 32;
    final rgba = Uint8List(size * size * 4);
    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        final i = (y * size + x) * 4;
        final inWaist = y >= 3 && y <= 13 && x >= 10 && x <= 21;
        final inLegs = y >= 14 && y <= 29 && ((x >= 10 && x <= 14) || (x >= 17 && x <= 21));
        if (inWaist || inLegs) {
          rgba[i] = 60;
          rgba[i + 1] = 60;
          rgba[i + 2] = 65;
        } else {
          rgba[i] = 245;
          rgba[i + 1] = 245;
          rgba[i + 2] = 245;
        }
        rgba[i + 3] = 255;
      }
    }

    final result = analyzeGarmentRgba(rgba: rgba, width: size, height: size);
    expect(result.detectedKind, 'pantalon');
    expect(result.isHighConfidence, isTrue);
  });

  test('analyzeGarmentRgba detects rombos on cropped diagonal mesh without guessing shorts', () {
    const size = 48;
    final rgba = Uint8List(size * size * 4);
    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        final i = (y * size + x) * 4;
        final isDiag = ((x + y) % 10 == 0) || (((x - y) % 10 + 10) % 10 == 0);
        if (isDiag) {
          rgba[i] = 35;
          rgba[i + 1] = 70;
          rgba[i + 2] = 125;
        } else {
          rgba[i] = 126;
          rgba[i + 1] = 166;
          rgba[i + 2] = 216;
        }
        rgba[i + 3] = 255;
      }
    }

    final result = analyzeGarmentRgba(rgba: rgba, width: size, height: size);
    expect(result.pattern, 'rombos');
    expect(result.color2, isNotNull);
    expect(result.detectedKind, isNull);
  });
}
