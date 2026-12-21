import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_color.dart';
import '../../../core/theme/app_icon.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/weather/weather_service.dart';
import '../../../core/widgets/bottom_sheet_format.dart';
import '../../../core/widgets/button_format.dart';
import '../../../core/widgets/container_format.dart';
import '../../app_state/app_state.dart';
import '../../app_state/app_state_riverpod.dart';
import '../../wardrobe/domain/garment.dart';
import '../domain/outfit_suggester.dart';
import '../domain/plan_logic.dart';
import '../domain/plan_models.dart';
import 'widgets/closet_rack.dart';
import 'widgets/garment_figure.dart';
import 'widgets/status_widgets.dart';

class DayScreen extends ConsumerStatefulWidget {
  final AppDataState data;
  const DayScreen({super.key, required this.data});

  @override
  ConsumerState<DayScreen> createState() => _DayScreenState();
}

class _DayScreenState extends ConsumerState<DayScreen> {
  String? _selectedKey;
  int _slideDirection = 1; // 1 = derecha a izquierda (siguiente), -1 = anterior
  final Map<int, bool> _laundrySel = {};
  bool _showSuggestion = false;
  int _suggestionSeed = 0;

  void _selectDay(DateTime current, int delta) {
    setState(() {
      _slideDirection = delta >= 0 ? 1 : -1;
      _selectedKey = toDateKey(addDays(current, delta));
    });
  }

  Future<void> _confirmDeliver(
    BuildContext context,
    AppStateNotifier notifier,
    List<int> ids,
    String deliveredOn,
    String returnOn,
  ) async {
    final ctrl = TextEditingController();
    final weight = await showBottomSheetFormat<double?>(
      context: context,
      title: 'Entregar ${ids.length} prendas',
      builder: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Costo actual: \$${widget.data.costPerKg.toStringAsFixed(0)}/kg. El peso es opcional.',
            style: Theme.of(ctx).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: ctrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Peso en kilos (ej. 1.2)'),
          ),
          const SizedBox(height: 16),
          ButtonFormat(
            label: 'Registrar entrega',
            expand: true,
            onPressed: () {
              final raw = double.tryParse(ctrl.text.trim().replaceAll(',', '.'));
              Navigator.of(ctx).pop(raw);
            },
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (!mounted) return;
    await notifier.sendToLaundry(
      ids: ids,
      deliveredOn: deliveredOn,
      returnOn: returnOn,
      weightKg: weight != null && weight > 0 ? weight : null,
    );
    setState(_laundrySel.clear);
  }

  dynamic _weatherIconFor(DayWeather w) {
    final c = w.condition.toLowerCase();
    if (c.contains('tormenta')) return AppIcon.weatherStorm;
    if (c.contains('lluvia') || c.contains('chubasco')) return AppIcon.weatherRain;
    if (c.contains('nubla') || c.contains('niebla')) return AppIcon.weatherCloud;
    return AppIcon.weatherSun;
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayKey = toDateKey(today);
    final startKey = data.startDate;
    final endKey = data.endDate;
    final beforeStart = today.isBefore(parseDateKey(startKey));
    final defaultKey = beforeStart ? startKey : (todayKey.compareTo(endKey) > 0 ? endKey : todayKey);
    final rawViewKey = _selectedKey ?? defaultKey;
    final viewKey = rawViewKey.compareTo(startKey) < 0 ? startKey : rawViewKey;
    final viewDate = parseDateKey(viewKey);
    final viewWeek = cycleWeek(viewDate, startKey, weekCount: data.weekCount);
    final canMark = viewKey == todayKey && viewKey.compareTo(startKey) >= 0 && viewKey.compareTo(endKey) <= 0;
    final canGoPrev = viewKey.compareTo(startKey) > 0;
    final canGoNext = viewKey.compareTo(endKey) < 0;
    final weather = data.weatherByDate[viewKey];

    final activeGarments = data.activeGarments;
    final sim = simulateLaundry(
      activeGarments, data.slots, startKey, endKey,
      weekCount: data.weekCount, laundryDays: data.laundryDays,
      useCurrentState: true,
      fromKey: todayKey.compareTo(startKey) >= 0 ? todayKey : startKey,
    );
    final paraLavar = activeGarments.where((g) => g.status == GarmentStatus.paraLavar).toList();
    final enLavanderia = activeGarments.where((g) => g.status == GarmentStatus.enLavanderia).toList();

    final pans = activeGarments.where((g) => g.kind == 'pantalon' && g.category == 'dormir').firstOrNull;
    final shorts = activeGarments.where((g) => g.kind == 'shorts' && g.category == 'dormir').firstOrNull;
    final sleepTees = activeGarments.where((g) => g.kind == 'playera' && g.category == 'dormir').toList();
    final teeWithPans = sleepTees.isNotEmpty ? sleepTees[0] : null;
    final teeWithShorts = sleepTees.length > 1 ? sleepTees[1] : null;
    final pansInLaundry = pans != null &&
        pans.status == GarmentStatus.enLavanderia &&
        (pans.returnOn == null || pans.returnOn!.compareTo(viewKey) > 0);
    final shortsNight = shorts != null &&
        (sim.shortsNights.contains(viewKey) || (viewKey == todayKey && pansInLaundry));

    final groups = outfitFor(activeGarments, data.slots, weekdayMon(viewDate), viewWeek).map((grp) {
      if (grp.moment != 'dormir' || !shortsNight) return grp;
      if (grp.garments.any((g) => g.id == shorts.id)) return grp;
      final hasPans = pans != null && grp.garments.any((g) => g.id == pans.id);
      final keepPans = viewKey == todayKey && pans?.status != GarmentStatus.enLavanderia;
      final backupPair = teeWithShorts != null ? [shorts, teeWithShorts] : [shorts];
      final nextGarments = (keepPans || !hasPans)
          ? [...backupPair, ...grp.garments]
          : grp.garments.map((g) {
              if (g.id == pans.id) return shorts;
              if (teeWithPans != null && teeWithShorts != null && g.id == teeWithPans.id) return teeWithShorts;
              return g;
            }).toList();
      return OutfitGroup(moment: grp.moment, garments: nextGarments, fixed: grp.fixed, optionalIds: grp.optionalIds);
    }).toList();

    final marksByMoment = {
      for (final m in data.wearMarks.where((w) => w.date == viewKey)) m.moment: m.garmentIds.toSet(),
    };

    // Si hoy se uso una sugerencia en 'dia', mostrar esas prendas en el ropero.
    final byActiveId = {for (final g in activeGarments) g.id: g};
    final markedDiaIds = marksByMoment['dia'] ?? const <int>{};
    final diaGroupIndex = groups.indexWhere((g) => g.moment == 'dia');
    final hasCustomDiaMark = markedDiaIds.isNotEmpty &&
        (diaGroupIndex < 0 || !markedDiaIds.every((id) => groups[diaGroupIndex].garments.any((g) => g.id == id)));
    if (hasCustomDiaMark) {
      final customGarments = markedDiaIds.map((id) => byActiveId[id]).whereType<Garment>().toList();
      if (customGarments.isNotEmpty) {
        final customGroup = OutfitGroup(
          moment: 'dia', garments: customGarments, fixed: false, optionalIds: const {},
        );
        if (diaGroupIndex >= 0) {
          groups[diaGroupIndex] = customGroup;
        } else {
          groups.insert(0, customGroup);
        }
      }
    }

    final nextDelivery = sim.deliveries.where((d) => d.dateKey.compareTo(viewKey) >= 0).firstOrNull;
    final isViewDeliveryDay = nextDelivery?.dateKey == viewKey;
    final canDeliverNow = isViewDeliveryDay && viewKey == todayKey;
    final plannedToday = canDeliverNow && nextDelivery != null
        ? nextDelivery.garments.where((g) => g.status != GarmentStatus.enLavanderia).toList()
        : const <Garment>[];
    final checklist = viewKey == todayKey
        ? [
            ...paraLavar,
            ...plannedToday.where((g) => !paraLavar.any((p) => p.id == g.id)),
          ]
        : const <Garment>[];
    final canDeliverChecklist = viewKey == todayKey && checklist.isNotEmpty;
    final nextLaundryReturnKey = nextDelivery?.returnKey ??
        toDateKey(addDays(viewDate, daysUntilNextLaundryDay(weekdayMon(viewDate), data.laundryDays)));
    final notifier = ref.read(appStateProvider.notifier);
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
      children: [
        // Navegacion de fecha.
        Row(
          children: [
            IconButton(
              onPressed: canGoPrev ? () => _selectDay(viewDate, -1) : null,
              icon: const AppIcon(AppIcon.prev, size: 22),
              tooltip: 'Día anterior',
            ),
            Expanded(
              child: Column(
                children: [
                  Text(
                    _capitalize(formatDateEs(viewDate)),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 19),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${weekLabel(viewWeek)}${viewKey == todayKey ? ' · Hoy' : ''}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: canGoNext ? () => _selectDay(viewDate, 1) : null,
              icon: const AppIcon(AppIcon.next, size: 22),
              tooltip: 'Día siguiente',
            ),
          ],
        ),

        // Franja compacta de clima real del dia (solo si existe en los 7 dias de pronostico).
        if (weather != null) ...[
          const SizedBox(height: 8),
          ContainerFormat(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                AppIcon(_weatherIconFor(weather), size: 20, color: AppColor.primary(context)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        weather.tempCurrent != null
                            ? '${weather.tempCurrent!.round()}°C ahora · ${weather.condition}'
                            : '${weather.tempMin.round()}°–${weather.tempMax.round()}°C · ${weather.condition}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      if (data.activePeriod.city.isNotEmpty)
                        Text(
                          '${data.activePeriod.city} · ${weather.tempMin.round()}°–${weather.tempMax.round()}°C',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                if (weather.tempMin < 18)
                  Text(
                    weather.tempMin < 12 ? 'Lleva chamarra' : 'Lleva suéter',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColor.primary(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
        ],

        if (beforeStart) ...[
          const SizedBox(height: 8),
          ContainerFormat(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Text(
              'El periodo inicia el ${formatLongEs(startKey).toLowerCase()}. Mostrando el primer día.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurface),
            ),
          ),
        ] else if (todayKey.compareTo(endKey) > 0) ...[
          const SizedBox(height: 8),
          ContainerFormat(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Text(
              'El periodo terminó el ${formatLongEs(endKey).toLowerCase()}.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurface),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),

        // Ropero animado que responde a deslizar izquierda/derecha.
        GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragEnd: (details) {
            final v = details.primaryVelocity ?? 0;
            if (v < -250 && canGoNext) _selectDay(viewDate, 1);
            if (v > 250 && canGoPrev) _selectDay(viewDate, -1);
          },
          child: AnimatedSwitcher(
            duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 280),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, anim) {
              if (reduceMotion) return child;
              final offset = Tween<Offset>(
                begin: Offset(0.18 * _slideDirection, 0),
                end: Offset.zero,
              ).animate(anim);
              return FadeTransition(
                opacity: anim,
                child: SlideTransition(position: offset, child: child),
              );
            },
            child: Column(
              key: ValueKey(viewKey),
              children: [
                for (var i = 0; i < groups.length; i++) ...[
                  ClosetRackMomentCard(
                    group: groups[i],
                    markedIds: marksByMoment[groups[i].moment] ?? const <int>{},
                    canMark: canMark,
                    viewKey: viewKey,
                    staggerIndex: i,
                    notifier: notifier,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
              ],
            ),
          ),
        ),

        // Sugerencia alternativa descartable (reemplaza el atuendo del dia sin duplicar usos).
        if (!_showSuggestion)
          Align(
            alignment: Alignment.centerLeft,
            child: ButtonFormat(
              label: hasCustomDiaMark ? 'Cambiar sugerencia' : 'Sugerir alternativa',
              kind: ButtonKind.secondary,
              onPressed: () => setState(() {
                _showSuggestion = true;
                _suggestionSeed++;
              }),
            ),
          )
        else ...[
          Builder(builder: (context) {
            final suggestion = suggestOutfit(
              garments: activeGarments,
              slots: data.slots,
              today: viewDate,
              startKey: startKey,
              weekCount: data.weekCount,
              laundryDays: data.laundryDays,
              weather: weather,
              seed: _suggestionSeed,
            );
            final suggested = suggestion.garments;
            return ContainerFormat(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text('Sugerencia para hoy', style: Theme.of(context).textTheme.titleMedium)),
                      ButtonFormat(
                        label: 'Descartar',
                        kind: ButtonKind.text,
                        onPressed: () => setState(() => _showSuggestion = false),
                      ),
                    ],
                  ),
                  Text(suggestion.reason, style: Theme.of(context).textTheme.bodySmall),
                  if (suggested.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        for (final g in suggested)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GarmentFigure(garment: g, size: 36),
                              const SizedBox(width: 6),
                              Text(g.name, style: Theme.of(context).textTheme.bodyMedium),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if (_suggestionSeed > 1) ...[
                          ButtonFormat(
                            label: 'Anterior',
                            kind: ButtonKind.text,
                            onPressed: () => setState(() => _suggestionSeed--),
                          ),
                          const SizedBox(width: 4),
                        ],
                        Expanded(
                          child: ButtonFormat(
                            label: 'Otra opción',
                            kind: ButtonKind.secondary,
                            expand: true,
                            onPressed: () => setState(() => _suggestionSeed++),
                          ),
                        ),
                        if (canMark) ...[
                          const SizedBox(width: 8),
                          Expanded(
                            child: ButtonFormat(
                              label: 'Usar hoy',
                              expand: true,
                              onPressed: () {
                                notifier.replaceMomentWorn(
                                  date: viewKey,
                                  moment: 'dia',
                                  newGarmentIds: suggested.map((g) => g.id).toList(),
                                );
                                setState(() => _showSuggestion = false);
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            );
          }),
        ],
        const SizedBox(height: AppSpacing.md),

        // Canasta de lavanderia.
        AnimatedSize(
          duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          child: ContainerFormat(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const AppIcon(AppIcon.laundry, size: 20),
                    const SizedBox(width: 8),
                    Text('Canasta de lavandería', style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
                const SizedBox(height: 6),
                if (nextDelivery != null)
                  Text(
                    '${canDeliverNow ? (checklist.isEmpty ? 'No hay prendas para entregar hoy' : 'Hoy toca entregar') : (isViewDeliveryDay ? 'Entrega este día' : 'Próxima entrega proyectada')}: '
                    '${formatShortEs(nextDelivery.dateKey)} tarde · regresa ${formatShortEs(nextDelivery.returnKey)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  )
                else
                  Text(
                    paraLavar.isEmpty
                        ? 'No hay prendas para lavar por ahora.'
                        : 'Tienes ${paraLavar.length} ${paraLavar.length == 1 ? 'prenda lista' : 'prendas listas'} para lavar.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                if (sim.clashes.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Choque detectado: ${sim.clashes.first.message}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColor.warn(context), fontWeight: FontWeight.w600),
                  ),
                ],
                if (nextDelivery != null && !canDeliverNow) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      for (final g in nextDelivery.garments)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GarmentFigure(garment: g, size: 32),
                            const SizedBox(width: 6),
                            Text(g.name, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurface)),
                            if (nextDelivery.earlyIds.contains(g.id)) ...[
                              const SizedBox(width: 4),
                              Container(width: 6, height: 6, decoration: BoxDecoration(color: AppColor.warn(context), shape: BoxShape.circle)),
                            ],
                          ],
                        ),
                    ],
                  ),
                ],
                if (checklist.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    canDeliverNow ? 'En canasta para entregar (${checklist.length})' : 'En canasta (${checklist.length})',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 6),
                  for (final g in checklist)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      value: _laundrySel[g.id] ?? true,
                      onChanged: (v) => setState(() => _laundrySel[g.id] = v ?? true),
                      secondary: GarmentFigure(garment: g, size: 36),
                      title: Text(g.name, style: Theme.of(context).textTheme.bodyMedium),
                      subtitle: UsesBadge(garment: g),
                    ),
                  if (canDeliverChecklist) ...[
                    const SizedBox(height: 8),
                    ButtonFormat(
                      label: 'Entregar prendas',
                      expand: true,
                      onPressed: () {
                        final ids = checklist.where((g) => _laundrySel[g.id] ?? true).map((g) => g.id).toList();
                        if (ids.isEmpty) return;
                        _confirmDeliver(context, notifier, ids, viewKey, nextLaundryReturnKey);
                      },
                    ),
                  ],
                ],
                if (enLavanderia.isNotEmpty) ...[
                  const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
                  Text('En lavandería (${enLavanderia.length})', style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 6),
                  for (final g in enLavanderia) ...[
                    Row(
                      children: [
                        GarmentFigure(garment: g, size: 36),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(g.name, style: Theme.of(context).textTheme.bodyMedium),
                              Text(
                                g.returnOn != null ? 'Regresa ${formatShortEs(g.returnOn!)}' : 'En lavandería',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        ButtonFormat(
                          label: (g.returnOn == null || todayKey.compareTo(g.returnOn!) >= 0) ? 'Recibir' : 'Pendiente',
                          kind: ButtonKind.secondary,
                          onPressed: (g.returnOn == null || todayKey.compareTo(g.returnOn!) >= 0)
                              ? () => notifier.receiveFromLaundry([g.id])
                              : null,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                  ],
                  if (enLavanderia.any((g) => g.returnOn == null || todayKey.compareTo(g.returnOn!) >= 0))
                    ButtonFormat(
                      label: 'Recibir prendas de hoy',
                      kind: ButtonKind.secondary,
                      expand: true,
                      onPressed: () {
                        final ready = enLavanderia
                            .where((g) => g.returnOn == null || todayKey.compareTo(g.returnOn!) >= 0)
                            .map((g) => g.id)
                            .toList();
                        notifier.receiveFromLaundry(ready);
                      },
                    ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
