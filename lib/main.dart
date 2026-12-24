import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/notifications/notification_service.dart';
import 'core/theme/app_icon.dart';
import 'core/theme/global_theme.dart';
import 'core/widgets/bottom_bar_format.dart';
import 'core/widgets/button_format.dart';
import 'core/widgets/container_format.dart';
import 'core/widgets/glass_surface.dart';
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

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: WearwiseApp()));
}

class WearwiseApp extends ConsumerWidget {
  const WearwiseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(appStateProvider.select((s) => s.themeMode));
    final glassEnabled = ref.watch(appStateProvider.select((s) => s.glassEnabled));
    return ThemeRevealHost(
      child: GlassScope(
        enabled: glassEnabled,
        child: MaterialApp(
          navigatorKey: rootNavigatorKey,
          title: 'Wearwise',
          debugShowCheckedModeBanner: false,
          theme: GlobalTheme.light(glassEnabled: glassEnabled),
          darkTheme: GlobalTheme.dark(glassEnabled: glassEnabled),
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
  late final PageController _pageController = PageController();
  bool _sidebarCollapsed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await NotificationService.instance.init();
      await NotificationService.instance.requestPermission();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _selectTab(int i) {
    if (i == _index) return;
    setState(() => _index = i);
    if (_pageController.hasClients) {
      _pageController.jumpToPage(i);
    }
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
      content = PageView(
        controller: _pageController,
        onPageChanged: (i) {
          if (_index != i) setState(() => _index = i);
        },
        children: [
          _KeepAlivePage(child: DayScreen(data: state)),
          _KeepAlivePage(child: WeekScreen(data: state)),
          _KeepAlivePage(child: WardrobeScreen(data: state)),
          _KeepAlivePage(child: PeriodScreen(data: state)),
        ],
      );
    }

    final body = isWide
        ? Row(
            children: [
              SideBarFormat(
                items: sideItems,
                selectedIndex: _index,
                collapsed: _sidebarCollapsed,
                onToggleCollapse: () => setState(() => _sidebarCollapsed = !_sidebarCollapsed),
                onSelect: _selectTab,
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
                onSelected: _selectTab,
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

class _KeepAlivePage extends StatefulWidget {
  final Widget child;
  const _KeepAlivePage({required this.child});

  @override
  State<_KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<_KeepAlivePage> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
