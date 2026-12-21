import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_color.dart';
import '../theme/app_icon.dart';
import '../theme/app_spacing.dart';
import 'bottom_bar_format.dart';

// SideBar rail colapsable (240/76) sin divisores internos.
class SideBarFormat extends StatelessWidget {
  final List<NavDestinationItem> items;
  final int selectedIndex;
  final bool collapsed;
  final bool isDrawer;
  final VoidCallback? onToggleCollapse;
  final ValueChanged<int> onSelect;

  const SideBarFormat({
    super.key,
    required this.items,
    required this.selectedIndex,
    this.collapsed = false,
    this.isDrawer = false,
    this.onToggleCollapse,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final activeFg = AppColor.navActiveFg(context);
    final compact = collapsed && !isDrawer;
    final width = isDrawer ? 268.0 : (compact ? 76.0 : 240.0);
    final radius = BorderRadius.circular(AppSpacing.radiusLg);

    Widget buildItem(int index, NavDestinationItem item) {
      final active = selectedIndex == index;
      return Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: () => onSelect(index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            height: 48,
            padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 14),
            decoration: BoxDecoration(
              color: active ? AppColor.navActiveBg(context) : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
              border: active ? Border.all(color: AppColor.navActiveBorder(context)) : null,
            ),
            child: Row(
              mainAxisAlignment: compact ? MainAxisAlignment.center : MainAxisAlignment.start,
              children: [
                AppIcon(
                  item.icon,
                  size: 20,
                  color: active ? activeFg : scheme.onSurfaceVariant,
                  strokeWidth: active ? 2.1 : 1.7,
                ),
                if (!compact) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                        color: active ? activeFg : scheme.onSurface,
                      ),
                    ),
                  ),
                  if (item.badgeCount > 0)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(width: 8, height: 8, decoration: BoxDecoration(color: AppColor.warn(context), shape: BoxShape.circle)),
                        const SizedBox(width: 4),
                        Text('${item.badgeCount}', style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                      ],
                    ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 0, 12),
        child: RepaintBoundary(
          child: ClipRRect(
            borderRadius: radius,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: AppColor.glassBlur, sigmaY: AppColor.glassBlur),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                width: width,
                decoration: AppColor.glassDecoration(context, borderRadius: radius),
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                      child: Row(
                        children: [
                          if (!compact)
                            Expanded(
                              child: Text(
                                'Wearwise',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
                              ),
                            ),
                          if (!isDrawer && onToggleCollapse != null)
                            IconButton(
                              onPressed: onToggleCollapse,
                              icon: const AppIcon(AppIcon.collapse, size: 20),
                              tooltip: collapsed ? 'Expandir menú' : 'Colapsar menú',
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < items.length; i++) ...[
                              buildItem(i, items[i]),
                              if (i < items.length - 1) const SizedBox(height: 6),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
