import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_icon.dart';
import '../../../../core/widgets/button_format.dart';
import '../../../../core/widgets/container_format.dart';
import '../../../app_state/app_state_riverpod.dart';
import '../../../wardrobe/domain/garment.dart';
import '../../domain/plan_logic.dart';
import '../../domain/plan_models.dart';
import 'garment_figure.dart';
import 'status_widgets.dart';

// Momento del dia presentado como barra de ropero con ganchos animados.
class ClosetRackMomentCard extends StatefulWidget {
  final OutfitGroup group;
  final Set<int> markedIds;
  final bool canMark;
  final String viewKey;
  final int staggerIndex;
  final AppStateNotifier notifier;

  const ClosetRackMomentCard({
    super.key,
    required this.group,
    required this.markedIds,
    required this.canMark,
    required this.viewKey,
    required this.staggerIndex,
    required this.notifier,
  });

  @override
  State<ClosetRackMomentCard> createState() => _ClosetRackMomentCardState();
}

class _ClosetRackMomentCardState extends State<ClosetRackMomentCard> with SingleTickerProviderStateMixin {
  late final AnimationController _sway = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  );

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.staggerIndex * 90), () {
      if (mounted) _sway.forward();
    });
  }

  @override
  void dispose() {
    _sway.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final grp = widget.group;
    final countable = grp.garments
        .where((g) => g.maxUses > 0 && g.status != GarmentStatus.enLavanderia)
        .toList();
    final allMarked = countable.isNotEmpty && countable.every((g) => widget.markedIds.contains(g.id));
    final title = momentLabels[grp.moment] ?? grp.moment;
    final barColor = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.24);

    return ContainerFormat(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
              if (countable.isNotEmpty)
                ButtonFormat(
                  label: allMarked ? 'Deshacer uso' : 'Marcar usado',
                  kind: allMarked ? ButtonKind.secondary : ButtonKind.primary,
                  onPressed: widget.canMark
                      ? () => widget.notifier.markMomentWorn(
                            date: widget.viewKey,
                            moment: grp.moment,
                            garmentIds: countable.map((g) => g.id).toList(),
                            worn: !allMarked,
                          )
                      : null,
                ),
            ],
          ),
          const SizedBox(height: 14),
          // Barra horizontal del closet.
          Container(
            height: 4,
            decoration: BoxDecoration(
              color: barColor,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 520 ? 4 : (constraints.maxWidth >= 330 ? 3 : 2);
              const spacing = 8.0;
              final itemW = (constraints.maxWidth - spacing * (cols - 1)) / cols;
              return Wrap(
                spacing: spacing,
                runSpacing: 14,
                children: [
                  for (var i = 0; i < grp.garments.length; i++)
                    _HangingGarment(
                      garment: grp.garments[i],
                      width: itemW,
                      marked: widget.markedIds.contains(grp.garments[i].id),
                      canTap: widget.canMark &&
                          grp.garments[i].maxUses > 0 &&
                          grp.garments[i].status != GarmentStatus.enLavanderia,
                      sway: _sway,
                      phaseOffset: i * 0.65,
                      reduceMotion: reduceMotion,
                      barColor: barColor,
                      onTap: () => widget.notifier.markMomentWorn(
                        date: widget.viewKey,
                        moment: grp.moment,
                        garmentIds: [grp.garments[i].id],
                        worn: !widget.markedIds.contains(grp.garments[i].id),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HangingGarment extends StatelessWidget {
  final Garment garment;
  final double width;
  final bool marked;
  final bool canTap;
  final Animation<double> sway;
  final double phaseOffset;
  final bool reduceMotion;
  final Color barColor;
  final VoidCallback onTap;

  const _HangingGarment({
    required this.garment,
    required this.width,
    required this.marked,
    required this.canTap,
    required this.sway,
    required this.phaseOffset,
    required this.reduceMotion,
    required this.barColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = AnimatedSlide(
      offset: marked ? const Offset(0, 0.08) : Offset.zero,
      duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      child: AnimatedOpacity(
        opacity: marked ? 0.72 : 1.0,
        duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 260),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: canTap ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Column(
              children: [
                // Gancho superior sujeto a la barra.
                SizedBox(
                  width: 34,
                  height: 18,
                  child: CustomPaint(painter: _HangerHookPainter(barColor)),
                ),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    GarmentFigure(garment: garment, size: 62),
                    if (marked)
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(color: AppColor.ok(context), shape: BoxShape.circle),
                          child: const AppIcon(AppIcon.check, size: 12, color: AppColor.white),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  garment.name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                if (garment.status == GarmentStatus.enLavanderia)
                  const StatusDot(status: GarmentStatus.enLavanderia)
                else
                  UsesBadge(garment: garment),
              ],
            ),
          ),
        ),
      ),
    );

    return SizedBox(
      width: width,
      child: reduceMotion
          ? content
          : AnimatedBuilder(
              animation: sway,
              builder: (context, child) {
                final t = sway.value;
                // Balanceo amortiguado suave desde el gancho.
                final damping = math.pow(1 - t, 2.2);
                final angle = math.sin(t * math.pi * 2.4 + phaseOffset) * 0.055 * damping;
                final drop = (1 - Curves.easeOutCubic.transform(t)) * 10;
                return Transform.translate(
                  offset: Offset(0, -drop),
                  child: Transform.rotate(
                    angle: angle,
                    alignment: Alignment.topCenter,
                    child: child,
                  ),
                );
              },
              child: content,
            ),
    );
  }
}

class _HangerHookPainter extends CustomPainter {
  final Color color;
  const _HangerHookPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final cx = size.width / 2;
    final path = Path()
      ..moveTo(cx, 0)
      ..lineTo(cx, 7)
      ..moveTo(cx, 7)
      ..lineTo(4, size.height - 2)
      ..moveTo(cx, 7)
      ..lineTo(size.width - 4, size.height - 2);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant _HangerHookPainter oldDelegate) => oldDelegate.color != color;
}
