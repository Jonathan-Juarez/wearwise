import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/notifications/notification_service.dart';
import 'core/theme/app_icon.dart';
import 'core/theme/global_theme.dart';
import 'core/widgets/bottom_bar_format.dart';
import 'core/widgets/button_format.dart';
import 'core/widgets/container_format.dart';
import 'core/widgets/scaffold_format.dart';
import 'core/widgets/side_bar_format.dart';
import 'core/widgets/snack_bar_format.dart';
import 'core/widgets/theme_reveal.dart';
import 'features/app_state/app_state_riverpod.dart';
import 'features/plan/presentation/day_screen.dart';
import 'features/plan/presentation/week_screen.dart';
import 'features/settings/presentation/period_screen.dart';
import 'features/wardrobe/domain/garment.dart';
import 'features/wardrobe/presentation/wardrobe_screen.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  runApp(const ProviderScope(child: WearwiseApp()));
}

class WearwiseApp extends ConsumerWidget {
  const WearwiseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(appStateProvider.select((s) => s.themeMode));
    return ThemeRevealHost(
      child: MaterialApp(
        navigatorKey: rootNavigatorKey,
        title: 'Wearwise',
        debugShowCheckedModeBanner: false,
        theme: GlobalTheme.light(),
        darkTheme: GlobalTheme.dark(),
        themeMode: themeMode,
        scrollBehavior: const SmoothScrollBehavior(),
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('es', 'MX'), Locale('es')],
        home: const _MainShell(),
      ),
    );
  }
}

class _MainShell extends ConsumerStatefulWidget {
  const _MainShell();

  @override
  ConsumerState<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<_MainShell> with WidgetsBindingObserver {
  int _index = 0; // 0: Dia, 1: Semana, 2: Prendas, 3: Configuracion
  bool _sidebarCollapsed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationService.instance.requestPermission();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(appStateProvider.notifier).rescheduleNotifications();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(appStateProvider, (prev, next) {
      if (next.error != null && next.error != prev?.error) {
        SnackBarFormat().show(context, next.error!, isError: true);
        ref.read(appStateProvider.notifier).clearError();
      }
    });

    final state = ref.watch(appStateProvider);
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 600;
    final paraLavarCount = state.garments.where((g) => g.status == GarmentStatus.paraLavar).length;

    final mobileItems = [
      NavDestinationItem(label: 'Día', icon: AppIcon.day, badgeCount: paraLavarCount),
      const NavDestinationItem(label: 'Semana', icon: AppIcon.week),
      const NavDestinationItem(label: 'Prendas', icon: AppIcon.wardrobe),
      const NavDestinationItem(label: 'Ajustes', icon: AppIcon.settings),
    ];
    final sideItems = [
      NavDestinationItem(label: 'Día', icon: AppIcon.day, badgeCount: paraLavarCount),
      const NavDestinationItem(label: 'Semana', icon: AppIcon.week),
      const NavDestinationItem(label: 'Prendas', icon: AppIcon.wardrobe),
      const NavDestinationItem(label: 'Configuración', icon: AppIcon.settings),
    ];

    Widget content;
    if (state.loading) {
      content = _buildSkeleton(context);
    } else if (state.garments.isEmpty && state.error != null) {
      content = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ContainerFormat(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('No se pudo cargar tu plan.', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                ButtonFormat(label: 'Reintentar carga', onPressed: () => ref.read(appStateProvider.notifier).load()),
              ],
            ),
          ),
        ),
      );
    } else {
      content = switch (_index) {
        1 => WeekScreen(data: state),
        2 => WardrobeScreen(data: state),
        3 => PeriodScreen(data: state),
        _ => DayScreen(data: state),
      };
    }

    final body = isWide
        ? Row(
            children: [
              SideBarFormat(
                items: sideItems,
                selectedIndex: _index,
                collapsed: _sidebarCollapsed,
                onToggleCollapse: () => setState(() => _sidebarCollapsed = !_sidebarCollapsed),
                onSelect: (i) => setState(() => _index = i),
              ),
              Expanded(child: SafeArea(child: content)),
            ],
          )
        : SafeArea(bottom: false, child: content);

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: body,
        bottomNavigationBar: isWide
            ? null
            : BottomBarFormat(
                items: mobileItems,
                selectedIndex: _index,
                onSelected: (i) => setState(() => _index = i),
              ),
      ),
    );
  }

  Widget _buildSkeleton(BuildContext context) {
    final tint = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08);
    Widget box(double h, double w) => Container(
      height: h,
      width: w,
      decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(12)),
    );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(child: box(22, 180)),
        const SizedBox(height: 16),
        ContainerFormat(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              box(18, 120),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [box(64, 64), box(64, 64), box(64, 64)],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
