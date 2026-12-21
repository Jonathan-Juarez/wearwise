import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../wardrobe/domain/garment.dart';

// Silueta de prenda dibujada con CustomPainter en coordenadas 0..100.
class GarmentFigure extends StatelessWidget {
  final Garment garment;
  final double size;

  const GarmentFigure({super.key, required this.garment, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: garment.name,
      image: true,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _GarmentPainter(garment)),
      ),
    );
  }
}

class _GarmentPainter extends CustomPainter {
  final Garment g;
  const _GarmentPainter(this.g);

  Path _silhouette() {
    final p = Path();
    switch (g.kind) {
      case 'playera':
        p.moveTo(36, 16);
        p.lineTo(17, 27);
        p.lineTo(25, 45);
        p.lineTo(33, 41);
        p.lineTo(33, 84);
        p.lineTo(67, 84);
        p.lineTo(67, 41);
        p.lineTo(75, 45);
        p.lineTo(83, 27);
        p.lineTo(64, 16);
        p.quadraticBezierTo(50, 27, 36, 16);
        p.close();
      case 'manga_larga':
        p.moveTo(36, 15);
        p.lineTo(15, 23);
        p.lineTo(20, 80);
        p.lineTo(31, 78);
        p.lineTo(33, 47);
        p.lineTo(33, 85);
        p.lineTo(67, 85);
        p.lineTo(67, 47);
        p.lineTo(69, 78);
        p.lineTo(80, 80);
        p.lineTo(85, 23);
        p.lineTo(64, 15);
        p.quadraticBezierTo(50, 25, 36, 15);
        p.close();
      case 'camisa':
        p.moveTo(36, 14);
        p.lineTo(15, 22);
        p.lineTo(20, 80);
        p.lineTo(31, 78);
        p.lineTo(33, 47);
        p.lineTo(33, 86);
        p.lineTo(67, 86);
        p.lineTo(67, 47);
        p.lineTo(69, 78);
        p.lineTo(80, 80);
        p.lineTo(85, 22);
        p.lineTo(64, 14);
        p.lineTo(50, 26);
        p.close();
      case 'sueter':
        p.moveTo(36, 15);
        p.lineTo(15, 23);
        p.lineTo(20, 80);
        p.lineTo(31, 78);
        p.lineTo(33, 47);
        p.lineTo(33, 85);
        p.lineTo(67, 85);
        p.lineTo(67, 47);
        p.lineTo(69, 78);
        p.lineTo(80, 80);
        p.lineTo(85, 23);
        p.lineTo(64, 15);
        p.quadraticBezierTo(50, 24, 36, 15);
        p.close();
      case 'chamarra':
        p.moveTo(36, 13);
        p.lineTo(15, 21);
        p.lineTo(20, 80);
        p.lineTo(31, 78);
        p.lineTo(33, 46);
        p.lineTo(33, 86);
        p.lineTo(67, 86);
        p.lineTo(67, 46);
        p.lineTo(69, 78);
        p.lineTo(80, 80);
        p.lineTo(85, 21);
        p.lineTo(64, 13);
        p.lineTo(50, 22);
        p.close();
      case 'saco':
        p.moveTo(35, 13);
        p.lineTo(16, 21);
        p.lineTo(21, 80);
        p.lineTo(32, 78);
        p.lineTo(33, 46);
        p.lineTo(33, 87);
        p.lineTo(67, 87);
        p.lineTo(67, 46);
        p.lineTo(68, 78);
        p.lineTo(79, 80);
        p.lineTo(84, 21);
        p.lineTo(65, 13);
        p.lineTo(50, 34);
        p.close();
      case 'pantalon':
        p.moveTo(31, 13);
        p.lineTo(69, 13);
        p.lineTo(73, 87);
        p.lineTo(58, 87);
        p.lineTo(50, 42);
        p.lineTo(42, 87);
        p.lineTo(27, 87);
        p.close();
      case 'shorts':
        p.moveTo(30, 16);
        p.lineTo(70, 16);
        p.lineTo(74, 60);
        p.lineTo(57, 60);
        p.lineTo(50, 40);
        p.lineTo(43, 60);
        p.lineTo(26, 60);
        p.close();
      case 'corbata':
        p.moveTo(42, 12);
        p.lineTo(58, 12);
        p.lineTo(55, 26);
        p.lineTo(61, 66);
        p.lineTo(50, 88);
        p.lineTo(39, 66);
        p.lineTo(45, 26);
        p.close();
      case 'zapatos':
        p.moveTo(12, 70);
        p.lineTo(12, 54);
        p.quadraticBezierTo(28, 54, 40, 40);
        p.lineTo(52, 52);
        p.quadraticBezierTo(72, 56, 88, 63);
        p.lineTo(88, 74);
        p.lineTo(12, 74);
        p.close();
      default:
        p.addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(26, 13, 48, 74), const Radius.circular(7)));
    }
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);

    final color = AppColor.parseHex(g.color);
    final lum = (0.299 * color.r + 0.587 * color.g + 0.114 * color.b);
    final dark = lum < 0.45;
    final lineColor = dark ? const Color(0x66FFFFFF) : const Color(0x4714202E);
    final accent = g.color2 != null
        ? AppColor.parseHex(g.color2!)
        : (dark ? const Color(0xFFF7F7F2) : const Color(0xFF173B67));

    final body = _silhouette();
    canvas.drawPath(body, Paint()..color = color..style = PaintingStyle.fill);

    // Trazos vectoriales nitidos recortados dentro de la silueta.
    canvas.save();
    canvas.clipPath(body);
    _paintPattern(canvas, color, accent);
    _paintDetails(canvas, lineColor, dark);
    canvas.restore();

    canvas.drawPath(
      body,
      Paint()
        ..color = const Color(0x5914202E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
  }

  void _paintPattern(Canvas canvas, Color base, Color accent) {
    switch (g.pattern) {
      case 'dos_tonos':
        canvas.drawRect(const Rect.fromLTWH(50, 0, 50, 100), Paint()..color = accent.withValues(alpha: 0.92));
        canvas.drawRect(const Rect.fromLTWH(47, 0, 6, 100), Paint()..color = base);
      case 'diseno':
        final band = Path()
          ..moveTo(0, 62)
          ..lineTo(100, 34)
          ..lineTo(100, 48)
          ..lineTo(0, 76)
          ..close();
        canvas.drawPath(band, Paint()..color = accent.withValues(alpha: 0.9));
        canvas.drawCircle(const Offset(50, 38), 7, Paint()..color = accent.withValues(alpha: 0.9));
      case 'logo':
        canvas.drawCircle(const Offset(61, 36), 7, Paint()..color = accent);
        final star = Path();
        for (var i = 0; i < 10; i++) {
          final r = i.isEven ? 5.2 : 2.3;
          final a = -math.pi / 2 + i * math.pi / 5;
          final pt = Offset(61 + r * math.cos(a), 36 + r * math.sin(a));
          if (i == 0) {
            star.moveTo(pt.dx, pt.dy);
          } else {
            star.lineTo(pt.dx, pt.dy);
          }
        }
        star.close();
        canvas.drawPath(star, Paint()..color = const Color(0xBF14202E));
      case 'linea':
        canvas.drawLine(const Offset(0, 60), const Offset(100, 60), Paint()..color = accent..strokeWidth = 7);
        canvas.drawLine(const Offset(0, 70), const Offset(100, 70), Paint()..color = accent.withValues(alpha: 0.85)..strokeWidth = 3);
      case 'cuadritos':
        for (final x in [40.0, 48.0, 56.0]) {
          for (final y in [32.0, 42.0, 52.0, 62.0]) {
            final op = ((x + y).toInt() % 20 == 12) ? 0.9 : 0.55;
            canvas.drawRRect(
              RRect.fromRectAndRadius(Rect.fromLTWH(x - 3, y - 3, 6, 6), const Radius.circular(1)),
              Paint()..color = accent.withValues(alpha: op),
            );
          }
        }
      case 'rombos':
        canvas.save();
        canvas.clipRect(const Rect.fromLTWH(33, 14, 34, 72));
        final stroke = Paint()
          ..color = accent.withValues(alpha: 0.6)
          ..strokeWidth = 1.6
          ..style = PaintingStyle.stroke;
        for (final o in [-50.0, -32.0, -14.0, 4.0, 22.0, 40.0, 58.0, 76.0]) {
          canvas.drawLine(Offset(o, 0), Offset(o + 100, 100), stroke);
          canvas.drawLine(Offset(o + 100, 0), Offset(o, 100), stroke);
        }
        canvas.restore();
      case 'mezclilla':
        final dash = Paint()..color = const Color(0x8CFFFFFF)..strokeWidth = 2;
        for (var x = 33.0; x < 67.0; x += 7.0) {
          canvas.drawLine(Offset(x, 30), Offset(math.min(x + 4, 67), 30), dash);
          canvas.drawLine(Offset(x, 78), Offset(math.min(x + 4, 67), 78), dash);
        }
    }
  }

  void _paintDetails(Canvas canvas, Color lineColor, bool dark) {
    final stroke = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    switch (g.kind) {
      case 'camisa':
        canvas.drawLine(const Offset(50, 26), const Offset(50, 86), stroke);
        final collar = Path()
          ..moveTo(36, 14)..lineTo(50, 26)..lineTo(42, 34)
          ..moveTo(64, 14)..lineTo(50, 26)..lineTo(58, 34);
        canvas.drawPath(collar, stroke);
        final btnPaint = Paint()..color = lineColor;
        for (final y in [38.0, 50.0, 62.0, 74.0]) {
          canvas.drawCircle(Offset(50, y), 1.8, btnPaint);
        }
      case 'chamarra':
        canvas.drawLine(const Offset(50, 22), const Offset(50, 86), stroke..strokeWidth = 2.5);
        final neck = Path()..moveTo(36, 13)..lineTo(50, 22)..lineTo(64, 13);
        canvas.drawPath(neck, stroke..strokeWidth = 2);
        canvas.drawLine(const Offset(33, 76), const Offset(67, 76), stroke);
      case 'saco':
        final shirt = Path()..moveTo(50, 34)..lineTo(42, 87)..lineTo(58, 87)..close();
        canvas.drawPath(shirt, Paint()..color = (dark ? const Color(0xFFE8EDF3) : const Color(0xFFFFFFFF)).withValues(alpha: 0.95));
        final lapel = Path()
          ..moveTo(35, 13)..lineTo(50, 34)..lineTo(40, 44)
          ..moveTo(65, 13)..lineTo(50, 34)..lineTo(60, 44);
        canvas.drawPath(lapel, stroke);
      case 'sueter':
        canvas.drawLine(const Offset(33, 76), const Offset(67, 76), stroke);
        canvas.drawLine(const Offset(33, 81), const Offset(67, 81), stroke);
        final neck = Path()..moveTo(38, 15)..quadraticBezierTo(50, 23, 62, 15);
        canvas.drawPath(neck, stroke..strokeWidth = 3);
      case 'pantalon':
        canvas.drawLine(const Offset(31, 22), const Offset(69, 22), stroke..strokeWidth = 2.5);
        canvas.drawLine(const Offset(50, 22), const Offset(50, 42), stroke..strokeWidth = 2);
        final pockets = Path()
          ..moveTo(34, 24)..quadraticBezierTo(40, 32, 46, 33)
          ..moveTo(66, 24)..quadraticBezierTo(60, 32, 54, 33);
        canvas.drawPath(pockets, stroke);
      case 'shorts':
        canvas.drawLine(const Offset(30, 25), const Offset(70, 25), stroke..strokeWidth = 2.5);
        canvas.drawLine(const Offset(50, 25), const Offset(50, 40), stroke..strokeWidth = 2);
        final pockets = Path()
          ..moveTo(33, 27)..quadraticBezierTo(39, 35, 45, 36)
          ..moveTo(67, 27)..quadraticBezierTo(61, 35, 55, 36);
        canvas.drawPath(pockets, stroke);
        canvas.drawLine(const Offset(27, 53), const Offset(44, 53), stroke);
        canvas.drawLine(const Offset(56, 53), const Offset(73, 53), stroke);
      case 'corbata':
        final knot = Path()..moveTo(42, 12)..lineTo(58, 12)..lineTo(55, 26)..lineTo(45, 26)..close();
        canvas.drawPath(knot, Paint()..color = lineColor.withValues(alpha: 0.5));
      case 'zapatos':
        canvas.drawLine(const Offset(12, 68), const Offset(88, 68), stroke..strokeWidth = 2.5);
        canvas.drawLine(const Offset(40, 46), const Offset(48, 54), stroke..strokeWidth = 2);
        canvas.drawLine(const Offset(46, 42), const Offset(54, 50), stroke);
      case 'toalla':
      case 'otro':
        canvas.drawLine(const Offset(26, 30), const Offset(74, 30), stroke..strokeWidth = 3);
        canvas.drawLine(const Offset(26, 70), const Offset(74, 70), stroke);
        if (g.kind == 'otro') {
          canvas.drawLine(const Offset(26, 50), const Offset(74, 50), stroke..strokeWidth = 2);
        }
    }
  }

  @override
  bool shouldRepaint(covariant _GarmentPainter oldDelegate) => oldDelegate.g != g;
}
