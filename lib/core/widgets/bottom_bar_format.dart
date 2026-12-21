import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_color.dart';
import '../theme/app_icon.dart';

class NavDestinationItem {
  final String label;
  final dynamic icon;
  final int badgeCount;

  const NavDestinationItem({required this.label, required this.icon, this.badgeCount = 0});
}

// BottomBar capsula glass con pildora activa deslizante.
class BottomBarFormat extends StatelessWidget {
  final List<NavDestinationItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const BottomBarFormat({
    super.key, required this.items, required this.selectedIndex, required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final activeFg = AppColor.navActiveFg(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: RepaintBoundary(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: AppColor.glassBlur, sigmaY: AppColor.glassBlur),
              child: Container(
                height: 62,
                padding: const EdgeInsets.all(6),
                decoration: AppColor.glassDecoration(context, borderRadius: BorderRadius.circular(999)),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final itemWidth = constraints.maxWidth / items.length;
                    final showPill = selectedIndex >= 0 && selectedIndex < items.length;
                    return Stack(
                      children: [
                        if (showPill)
                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOutCubic,
                            left: selectedIndex * itemWidth,
                            top: 0, bottom: 0, width: itemWidth,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: AppColor.navActiveBg(context),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: AppColor.navActiveBorder(context)),
                              ),
                            ),
                          ),
                        Row(
                          children: [
                            for (var i = 0; i < items.length; i++)
                              Expanded(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(999),
                                  onTap: () => onSelected(i),
                                  child: Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        AppIcon(
                                          items[i].icon,
                                          size: 20,
                                          color: i == selectedIndex ? activeFg : scheme.onSurfaceVariant,
                                          strokeWidth: i == selectedIndex ? 2.1 : 1.7,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          items[i].label,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: i == selectedIndex ? FontWeight.w700 : FontWeight.w600,
                                            color: i == selectedIndex ? activeFg : scheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
