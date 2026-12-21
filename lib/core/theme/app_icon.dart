import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

// Iconos HugeIcons centralizados para toda la app.
class AppIcon extends StatelessWidget {
  final dynamic icon;
  final double size;
  final Color? color;
  final double strokeWidth;

  const AppIcon(this.icon, {super.key, this.size = 22, this.color, this.strokeWidth = 1.8});

  static const day = HugeIcons.strokeRoundedCalendar01;
  static const week = HugeIcons.strokeRoundedCalendar03;
  static const wardrobe = HugeIcons.strokeRoundedHanger;
  static const period = HugeIcons.strokeRoundedDateTime;
  static const settings = HugeIcons.strokeRoundedSettings01;
  static const laundry = HugeIcons.strokeRoundedWashingMachine;
  static const menu = HugeIcons.strokeRoundedMenu01;
  static const close = HugeIcons.strokeRoundedCancel01;
  static const add = HugeIcons.strokeRoundedAdd01;
  static const edit = HugeIcons.strokeRoundedEdit02;
  static const delete = HugeIcons.strokeRoundedDelete02;
  static const check = HugeIcons.strokeRoundedCheckmarkCircle02;
  static const prev = HugeIcons.strokeRoundedArrowLeft01;
  static const next = HugeIcons.strokeRoundedArrowRight01;
  static const download = HugeIcons.strokeRoundedDownload04;
  static const reset = HugeIcons.strokeRoundedRefresh;
  static const bell = HugeIcons.strokeRoundedNotification02;
  static const theme = HugeIcons.strokeRoundedSun03;
  static const collapse = HugeIcons.strokeRoundedSidebarLeft01;
  static const warning = HugeIcons.strokeRoundedAlert02;
  static const weatherSun = HugeIcons.strokeRoundedSun03;
  static const weatherCloud = HugeIcons.strokeRoundedCloud;
  static const weatherRain = HugeIcons.strokeRoundedCloudAngledRain;
  static const weatherStorm = HugeIcons.strokeRoundedCloudAngledZap;

  @override
  Widget build(BuildContext context) {
    return HugeIcon(
      icon: icon,
      size: size,
      color: color ?? IconTheme.of(context).color ?? Theme.of(context).colorScheme.onSurface,
      strokeWidth: strokeWidth,
    );
  }
}
