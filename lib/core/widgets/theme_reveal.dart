import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

// Controlador global para disparar revelacion circular al cambiar de tema.
class ThemeRevealScope extends InheritedWidget {
  final Future<void> Function(Offset globalOrigin, VoidCallback applyTheme) reveal;

  const ThemeRevealScope({super.key, required this.reveal, required super.child});

  static ThemeRevealScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ThemeRevealScope>();

  @override
  bool updateShouldNotify(covariant ThemeRevealScope oldWidget) => reveal != oldWidget.reveal;
}

class ThemeRevealHost extends StatefulWidget {
  final Widget child;
  const ThemeRevealHost({super.key, required this.child});

  @override
  State<ThemeRevealHost> createState() => _ThemeRevealHostState();
}

class _ThemeRevealHostState extends State<ThemeRevealHost> with SingleTickerProviderStateMixin {
  final _boundaryKey = GlobalKey();
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  ui.Image? _snapshot;
  Offset _origin = Offset.zero;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _snapshot?.dispose();
        if (mounted) setState(() => _snapshot = null);
      }
    });
  }

  @override
  void dispose() {
    _snapshot?.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _reveal(Offset origin, VoidCallback applyTheme) async {
    final boundary = _boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) {
      applyTheme();
      return;
    }
    try {
      final dpr = MediaQuery.devicePixelRatioOf(context);
      final image = await boundary.toImage(pixelRatio: dpr);
      _snapshot?.dispose();
      _controller.value = 0;
      setState(() {
        _snapshot = image;
        _origin = origin;
      });
      applyTheme();
      await WidgetsBinding.instance.endOfFrame;
      await _controller.forward(from: 0);
    } catch (_) {
      applyTheme();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ThemeRevealScope(
      reveal: _reveal,
      child: Stack(
        alignment: Alignment.topLeft,
        fit: StackFit.expand,
        children: [
          RepaintBoundary(key: _boundaryKey, child: widget.child),
          if (_snapshot != null)
            IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final progress = Curves.easeOutCubic.transform(_controller.value);
                  return ClipPath(
                    clipper: _InverseCircleClipper(origin: _origin, progress: progress),
                    child: RawImage(image: _snapshot, fit: BoxFit.fill),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _InverseCircleClipper extends CustomClipper<Path> {
  final Offset origin;
  final double progress;

  const _InverseCircleClipper({required this.origin, required this.progress});

  @override
  Path getClip(Size size) {
    final dx = math.max(origin.dx, size.width - origin.dx);
    final dy = math.max(origin.dy, size.height - origin.dy);
    final maxRadius = math.sqrt(dx * dx + dy * dy);
    final radius = maxRadius * progress;
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addOval(Rect.fromCircle(center: origin, radius: radius));
  }

  @override
  bool shouldReclip(covariant _InverseCircleClipper oldClipper) =>
      oldClipper.progress != progress || oldClipper.origin != origin;
}
