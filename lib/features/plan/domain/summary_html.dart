import '../../wardrobe/domain/garment.dart';
import 'plan_logic.dart';
import 'plan_models.dart';

const _shapes = <String, String>{
  'playera': 'M36 16 L17 27 L25 45 L33 41 L33 84 L67 84 L67 41 L75 45 L83 27 L64 16 Q50 27 36 16 Z',
  'manga_larga': 'M36 15 L15 23 L20 80 L31 78 L33 47 L33 85 L67 85 L67 47 L69 78 L80 80 L85 23 L64 15 Q50 25 36 15 Z',
  'camisa': 'M36 14 L15 22 L20 80 L31 78 L33 47 L33 86 L67 86 L67 47 L69 78 L80 80 L85 22 L64 14 L50 26 Z',
  'sueter': 'M36 15 L15 23 L20 80 L31 78 L33 47 L33 85 L67 85 L67 47 L69 78 L80 80 L85 23 L64 15 Q50 24 36 15 Z',
  'chamarra': 'M36 13 L15 21 L20 80 L31 78 L33 46 L33 86 L67 86 L67 46 L69 78 L80 80 L85 21 L64 13 L50 22 Z',
  'saco': 'M35 13 L16 21 L21 80 L32 78 L33 46 L33 87 L67 87 L67 46 L68 78 L79 80 L84 21 L65 13 L50 34 Z',
  'pantalon': 'M31 13 L69 13 L73 87 L58 87 L50 42 L42 87 L27 87 Z',
  'shorts': 'M30 16 L70 16 L74 60 L57 60 L50 40 L43 60 L26 60 Z',
  'corbata': 'M42 12 L58 12 L55 26 L61 66 L50 88 L39 66 L45 26 Z',
  'zapatos': 'M12 70 L12 54 Q28 54 40 40 L52 52 Q72 56 88 63 L88 74 L12 74 Z',
};

double _luminance(String hex) {
  final clean = hex.replaceFirst('#', '');
  final n = int.tryParse(clean, radix: 16) ?? 0x888888;
  final r = (n >> 16) & 255;
  final g = (n >> 8) & 255;
  final b = n & 255;
  return (0.299 * r + 0.587 * g + 0.114 * b) / 255;
}

String _esc(String text) => text
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

final _hexColor = RegExp(r'^#[0-9a-fA-F]{6}$');

String _safeColor(String? color, String fallback) =>
    color != null && _hexColor.hasMatch(color) ? color : fallback;

String _garmentSvg(Garment g, int uid, [int size = 38]) {
  final color = _safeColor(g.color, '#888888');
  final dark = _luminance(color) < 0.45;
  final line = dark ? 'rgba(255,255,255,0.4)' : 'rgba(20,32,46,0.28)';
  final accent = _safeColor(g.color2, dark ? '#F7F7F2' : '#173B67');
  final shape = _shapes[g.kind];
  final body = shape != null
      ? '<path d="$shape" fill="$color" stroke="rgba(20,32,46,0.35)" stroke-width="2" stroke-linejoin="round"/>'
      : '<rect x="26" y="13" width="48" height="74" rx="7" fill="$color" stroke="rgba(20,32,46,0.35)" stroke-width="2"/>';
  final clipBody = shape != null ? '<path d="$shape"/>' : '<rect x="26" y="13" width="48" height="74" rx="7"/>';
  final parts = <String>[];
  switch (g.pattern) {
    case 'dos_tonos':
      parts.add('<rect x="50" y="0" width="50" height="100" fill="$accent" opacity="0.92"/><rect x="47" y="0" width="6" height="100" fill="$color"/>');
    case 'diseno':
      parts.add('<path d="M0 62 L100 34 L100 48 L0 76 Z" fill="$accent" opacity="0.9"/><circle cx="50" cy="38" r="7" fill="$accent" opacity="0.9"/>');
    case 'logo':
      parts.add('<circle cx="61" cy="36" r="7" fill="$accent"/><path d="M61 31 L63 34.5 L66.5 35 L64 37.5 L64.8 41 L61 39.2 L57.2 41 L58 37.5 L55.5 35 L59 34.5 Z" fill="rgba(20,32,46,0.75)"/>');
    case 'linea':
      parts.add('<path d="M0 60 L100 60" stroke="$accent" stroke-width="7"/><path d="M0 70 L100 70" stroke="$accent" stroke-width="3" opacity="0.85"/>');
    case 'cuadritos':
      for (final x in [40, 48, 56]) {
        for (final y in [32, 42, 52, 62]) {
          final op = (x + y) % 20 == 12 ? 0.9 : 0.55;
          parts.add('<rect x="${x - 3}" y="${y - 3}" width="6" height="6" rx="1" fill="$accent" opacity="$op"/>');
        }
      }
    case 'rombos':
      final lines = [-50, -32, -14, 4, 22, 40, 58, 76]
          .map((o) => '<path d="M$o 0 L${o + 100} 100" fill="none"/><path d="M${o + 100} 0 L$o 100" fill="none"/>')
          .join();
      parts.add('<g clip-path="url(#t$uid)" stroke="$accent" stroke-width="1.6" opacity="0.6">$lines</g>');
    case 'mezclilla':
      parts.add('<path d="M33 30 L67 30 M33 78 L67 78" stroke="rgba(255,255,255,0.55)" stroke-width="2" stroke-dasharray="4 3" fill="none"/>');
  }
  switch (g.kind) {
    case 'camisa':
      final btns = [38, 50, 62, 74].map((y) => '<circle cx="50" cy="$y" r="1.8" fill="$line"/>').join();
      parts.add('<path d="M50 26 L50 86" stroke="$line" stroke-width="2"/><path d="M36 14 L50 26 L42 34 M64 14 L50 26 L58 34" stroke="$line" stroke-width="2" fill="none"/>$btns');
    case 'chamarra':
      parts.add('<path d="M50 22 L50 86" stroke="$line" stroke-width="2.5"/><path d="M36 13 L50 22 L64 13" stroke="$line" stroke-width="2" fill="none"/><path d="M33 76 L67 76" stroke="$line" stroke-width="2"/>');
    case 'saco':
      parts.add('<path d="M50 34 L42 87 L58 87 Z" fill="${dark ? '#E8EDF3' : '#FFFFFF'}" opacity="0.95"/><path d="M35 13 L50 34 L40 44 M65 13 L50 34 L60 44" stroke="$line" stroke-width="2" fill="none"/>');
    case 'sueter':
      parts.add('<path d="M33 76 L67 76 M33 81 L67 81" stroke="$line" stroke-width="2"/><path d="M38 15 Q50 23 62 15" stroke="$line" stroke-width="3" fill="none"/>');
    case 'pantalon':
      parts.add('<path d="M31 22 L69 22" stroke="$line" stroke-width="2.5"/><path d="M50 22 L50 42" stroke="$line" stroke-width="2"/><path d="M34 24 Q40 32 46 33 M66 24 Q60 32 54 33" stroke="$line" stroke-width="2" fill="none"/>');
    case 'shorts':
      parts.add('<path d="M30 25 L70 25" stroke="$line" stroke-width="2.5"/><path d="M50 25 L50 40" stroke="$line" stroke-width="2"/><path d="M33 27 Q39 35 45 36 M67 27 Q61 35 55 36" stroke="$line" stroke-width="2" fill="none"/><path d="M27 53 L44 53 M56 53 L73 53" stroke="$line" stroke-width="2"/>');
    case 'corbata':
      parts.add('<path d="M42 12 L58 12 L55 26 L45 26 Z" fill="$line" opacity="0.5"/>');
    case 'zapatos':
      parts.add('<path d="M12 68 L88 68" stroke="$line" stroke-width="2.5"/><path d="M40 46 L48 54 M46 42 L54 50" stroke="$line" stroke-width="2"/>');
    case 'toalla':
    case 'otro':
      final mid = g.kind == 'otro' ? '<path d="M26 50 L74 50" stroke="$line" stroke-width="2"/>' : '';
      parts.add('<path d="M26 30 L74 30 M26 70 L74 70" stroke="$line" stroke-width="3"/>$mid');
  }
  return '<svg width="$size" height="$size" viewBox="0 0 100 100" role="img" aria-label="${_esc(g.name)}">'
      '<defs><clipPath id="c$uid">$clipBody</clipPath><clipPath id="t$uid"><rect x="33" y="14" width="34" height="72"/></clipPath></defs>'
      '$body<g clip-path="url(#c$uid)">${parts.join()}</g></svg>';
}

const _summaryCss = '''
:root{color-scheme:light dark;--bg:#eef1f6;--bg-2:#e2e8f1;--text:#14202e;--dim:#46586b;--border:#d3dce7;--accent:#1d6fd6;--warn:#9a4a08;--glass-bg:rgba(255,255,255,.52);--glass-border:rgba(71,85,105,.22);--glass-shadow:0 12px 32px rgba(23,59,103,.12);--tonal-bg:rgba(20,32,46,.06);--tonal-border:rgba(20,32,46,.16);--glow:rgba(29,111,214,.04)}
@media (prefers-color-scheme:dark){:root{--bg:#010915;--bg-2:#06182e;--text:#eef3f9;--dim:#a7b8c9;--border:#22344a;--accent:#4b96e8;--warn:#f2b25c;--glass-bg:rgba(17,26,39,.52);--glass-border:rgba(255,255,255,.14);--glass-shadow:0 12px 32px rgba(0,0,0,.38);--tonal-bg:rgba(238,243,249,.06);--tonal-border:rgba(238,243,249,.16);--glow:rgba(75,150,232,.08)}}
*{box-sizing:border-box}body{margin:0;color:var(--text);font-family:system-ui,-apple-system,"Segoe UI",sans-serif;line-height:1.5;background:radial-gradient(560px 380px at 85% -60px,var(--glow),transparent 70%),linear-gradient(155deg,var(--bg) 0%,var(--bg-2) 100%);background-attachment:fixed}
main{max-width:48rem;margin:0 auto;padding:1rem 1rem 3rem}
h1{font-size:1.6rem;margin:.4rem 0 .2rem}.sub{color:var(--dim);margin:0 0 1rem}
nav{display:flex;flex-wrap:wrap;gap:.5rem;margin:0 0 1.4rem}
nav a{background:var(--tonal-bg);border:1px solid var(--tonal-border);border-radius:999px;padding:.55rem 1rem;color:var(--text);font-weight:600;text-decoration:none}
section.week{margin:0 0 2rem}section.week>h2{font-size:1.45rem;margin:0}
.dates{color:var(--dim);margin:.15rem 0 1rem}.dates strong{color:var(--text)}
.day{background:var(--glass-bg);border:1px solid var(--glass-border);box-shadow:var(--glass-shadow);border-radius:24px;padding:1rem;margin:0 0 1rem}
.day h3{font-size:1.12rem;margin:0 0 .4rem}
.badge{color:var(--dim);font-size:.78rem;font-weight:500;vertical-align:middle;white-space:nowrap;margin-left:.5rem}
.badge::before{content:"";display:inline-block;width:8px;height:8px;border-radius:999px;background:var(--warn);margin-right:.4rem}
.moment{margin:.7rem 0 0}.moment h4{margin:0 0 .35rem;font-size:.85rem;font-weight:600;color:var(--dim)}
.chips{display:flex;flex-wrap:wrap;gap:.5rem;list-style:none;margin:0;padding:0}
.chips li{display:flex;align-items:center;gap:.5rem;padding:.25rem .5rem .25rem .25rem;font-size:.92rem;font-weight:500;line-height:1.25}
.chips svg{flex-shrink:0}
.free{color:var(--dim);font-size:.92rem;margin:.3rem 0 0}
.rules{background:var(--glass-bg);border:1px solid var(--glass-border);box-shadow:var(--glass-shadow);border-radius:24px;padding:1rem}
.rules h2{font-size:1.45rem;margin:0 0 .6rem}.rules h3{font-size:1.05rem;margin:1.1rem 0 .35rem}
.rules p{margin:.3rem 0}.rules ul{margin:.3rem 0;padding-left:1.2rem}.rules li{margin:.25rem 0}
.pair{display:flex;flex-wrap:wrap;align-items:center;gap:.5rem;margin:.45rem 0}
.pair .tag{font-weight:700;min-width:3.6rem}
.uses{display:grid;grid-template-columns:auto 1fr;gap:.35rem .9rem;margin:.4rem 0}
.uses dt{font-weight:700;white-space:nowrap}.uses dd{margin:0;color:var(--dim)}
''';

// Genera un HTML autocontenido con semanas A/B/C y reglas para ver sin internet.
String buildSummaryHtml({
  required List<Garment> garments,
  required List<PlanSlot> slots,
  required String startKey,
  required String endKey,
  required String generatedKey,
  int weekCount = 3,
}) {
  final count = weekCount < 1 ? 1 : weekCount;
  final ranges = weekRanges(startKey, endKey, weekCount: count);
  final anchor = cycleAnchor(startKey);
  final start = parseDateKey(startKey);
  var uid = 0;
  String chip(Garment g) => '<li data-garment-id="${g.id}">${_garmentSvg(g, uid++)}<span>${_esc(g.name)}</span></li>';

  final weekSections = [for (var w = 1; w <= count; w++) w].map((week) {
    final days = [for (var i = 0; i < 7; i++) i].map((i) {
      final weekday = i + 1;
      final groups = outfitFor(garments, slots, weekday, week).where((grp) => grp.moment != 'dormir').toList();
      final badge = weekday == 3 || weekday == 7 ? ' <span class="badge">Lavandería · tarde</span>' : '';
      final moments = groups.isEmpty
          ? '<p class="free">Día libre.</p>'
          : groups.map((grp) {
              final label = momentLabels[grp.moment] ?? grp.moment;
              return '<div class="moment" data-moment="${grp.moment}"><h4>$label</h4>'
                  '<ul class="chips">${grp.garments.map(chip).join()}</ul></div>';
            }).join();
      return '<section class="day" data-week="$week" data-weekday="$weekday"><h3>${weekdayNames[i]}$badge</h3>$moments</section>';
    }).join('\n');
    final preNote = week == 1 && start.isBefore(anchor)
        ? '<p class="dates">El <strong>${formatLongEs(startKey).toLowerCase()}</strong>, tu regreso, va como ${weekdayNames[weekdayMon(start) - 1].toLowerCase()} de la Semana 1.</p>'
        : '';
    return '<section class="week" id="semana-$week">'
        '<h2>Semana $week</h2>'
        '<p class="dates"><strong>${(ranges[week] ?? const []).join(' · ')}</strong></p>$preNote$days</section>';
  }).join('\n');

  final pans = garments.where((g) => g.kind == 'pantalon' && g.category == 'dormir').firstOrNull;
  final shorts = garments.where((g) => g.kind == 'shorts' && g.category == 'dormir').firstOrNull;
  final sleepTees = garments.where((g) => g.kind == 'playera' && g.category == 'dormir').toList();
  final sleepPairs = <List<Garment>>[];
  if (pans != null && sleepTees.isNotEmpty) sleepPairs.add([pans, sleepTees[0]]);
  if (shorts != null && sleepTees.length > 1) sleepPairs.add([shorts, sleepTees[1]]);
  final sleepUses = (pans?.maxUses ?? shorts?.maxUses ?? 6) == 0 ? 6 : (pans?.maxUses ?? shorts?.maxUses ?? 6);
  final sleepHtml = sleepPairs.isNotEmpty
      ? '<p>Duerme con un par <strong>$sleepUses noches seguidas</strong>; al cumplirlas entra el otro par y el par cumplido se entrega junto en la próxima lavandería (miércoles o domingo).</p>'
          '${[for (var i = 0; i < sleepPairs.length; i++) '<div class="pair"><span class="tag">Par ${i + 1}</span><ul class="chips">${sleepPairs[i].map(chip).join()}</ul></div>'].join()}'
      : '<p>Duerme con un par $sleepUses noches seguidas y luego cambia al otro par.</p>';

  final byUses = <int, List<String>>{};
  for (final g in garments) {
    byUses.putIfAbsent(g.maxUses, () => <String>[]).add(g.name);
  }
  final sortedUses = byUses.entries.where((e) => e.key > 0).toList()..sort((a, b) => a.key.compareTo(b.key));
  final usesRows = sortedUses
      .map((e) => '<dt>${e.key} ${e.key == 1 ? 'uso' : 'usos'}</dt><dd>${e.value.map(_esc).join(' · ')}</dd>')
      .join();
  final noCounter = byUses[0] ?? const [];
  final usesHtml = '<dl class="uses">$usesRows</dl>'
      '${noCounter.isNotEmpty ? '<p><strong>Sin contador</strong> (no se lavan en el periodo): ${noCounter.map(_esc).join(' · ')}.</p>' : ''}';

  return '''<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Wearwise · Resumen</title>
<style>$_summaryCss</style>
</head>
<body>
<main>
<h1>Wearwise</h1>
<p class="sub">Resumen de las semanas del ciclo para ver sin internet.<br>
Periodo: ${formatLongEs(startKey).toLowerCase()} al ${formatLongEs(endKey).toLowerCase()} · Generado el ${formatLongEs(generatedKey).toLowerCase()}.</p>
<nav aria-label="Secciones">
${[for (var w = 1; w <= count; w++) '<a href="#semana-$w">Semana $w</a>'].join()}<a href="#reglas">Reglas</a>
</nav>
$weekSections
<section class="rules" id="reglas">
<h2>Reglas</h2>
<h3>Dormir por pares · $sleepUses usos</h3>
$sleepHtml
<h3>Usos antes de lavar</h3>
$usesHtml
<h3>Lavandería</h3>
<ul>
<li>Entregas <strong>miércoles y domingo en la tarde</strong>.</li>
<li>Lo entregado el miércoles regresa el <strong>domingo</strong>; lo entregado el domingo regresa el <strong>miércoles</strong>.</li>
<li>El ciclo se repite Semana A → B → C durante todo el periodo.</li>
<li>Referencia de costo: \$18/kg, cargas de 1 a 1.5 kg.</li>
</ul>
</section>
</main>
</body>
</html>
''';
}
