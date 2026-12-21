import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:wearwise/features/wardrobe/domain/photo_icon_analyzer.dart';

void main() {
  test('analyzeRgbaPixels detects solid primary color', () {
    const size = 10;
    final rgba = Uint8List(size * size * 4);
    for (var i = 0; i < size * size; i++) {
      rgba[i * 4] = 30;
      rgba[i * 4 + 1] = 74;
      rgba[i * 4 + 2] = 122;
      rgba[i * 4 + 3] = 255;
    }
    final result = analyzeRgbaPixels(rgba: rgba, width: size, height: size);
    expect(result.color, '#1E4A7A');
    expect(result.color2, isNull);
    expect(result.pattern, 'solido');
  });

  test('analyzeRgbaPixels detects two-tone split', () {
    const size = 20;
    final rgba = Uint8List(size * size * 4);
    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        final i = (y * size + x) * 4;
        if (x < size ~/ 2) {
          rgba[i] = 20;
          rgba[i + 1] = 20;
          rgba[i + 2] = 25;
        } else {
          rgba[i] = 240;
          rgba[i + 1] = 240;
          rgba[i + 2] = 240;
        }
        rgba[i + 3] = 255;
      }
    }
    final result = analyzeRgbaPixels(rgba: rgba, width: size, height: size);
    expect(result.color2, isNotNull);
    expect(result.pattern, 'dos_tonos');
  });
}
