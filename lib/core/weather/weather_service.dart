import 'dart:convert';
import 'package:http/http.dart' as http;

class DayWeather {
  final String dateKey;
  final double tempMin;
  final double tempMax;
  final double? tempCurrent;
  final String condition;

  const DayWeather({
    required this.dateKey,
    required this.tempMin,
    required this.tempMax,
    this.tempCurrent,
    required this.condition,
  });

  String get advice {
    if (tempMin < 12) return 'lleva chamarra';
    if (tempMin < 18) return 'lleva suéter';
    return 'clima templado';
  }

  String get shortLabel {
    final range = tempCurrent != null
        ? '${tempCurrent!.round()}°C (${tempMin.round()}°–${tempMax.round()}°)'
        : '${tempMin.round()}°–${tempMax.round()}°C';
    return '$range · $condition · $advice';
  }

  Map<String, dynamic> toJson() => {
    'dateKey': dateKey,
    'tempMin': tempMin,
    'tempMax': tempMax,
    if (tempCurrent != null) 'tempCurrent': tempCurrent,
    'condition': condition,
  };

  factory DayWeather.fromJson(Map<String, dynamic> json) => DayWeather(
    dateKey: json['dateKey'] as String? ?? '',
    tempMin: (json['tempMin'] as num?)?.toDouble() ?? 18,
    tempMax: (json['tempMax'] as num?)?.toDouble() ?? 24,
    tempCurrent: (json['tempCurrent'] as num?)?.toDouble(),
    condition: json['condition'] as String? ?? 'Despejado',
  );
}

// Cliente Open-Meteo (max 7 dias reales) y geocodificacion inversa gratuita.
class WeatherService {
  static String _wmoLabel(int code) {
    if (code == 0) return 'Despejado';
    if (code <= 3) return 'Nublado';
    if (code <= 48) return 'Niebla';
    if (code <= 67) return 'Lluvia';
    if (code <= 77) return 'Frío';
    if (code <= 82) return 'Chubascos';
    return 'Tormenta';
  }

  static Future<String?> reverseGeocodeCity(double lat, double lon) async {
    try {
      final uri = Uri.https('api.bigdatacloud.net', '/data/reverse-geocode-client', {
        'latitude': '$lat',
        'longitude': '$lon',
        'localityLanguage': 'es',
      });
      final res = await http.get(uri).timeout(const Duration(seconds: 3));
      if (res.statusCode != 200) return null;
      final map = jsonDecode(res.body) as Map<String, dynamic>;
      final city = (map['city'] as String?)?.trim();
      final locality = (map['locality'] as String?)?.trim();
      final region = (map['principalSubdivision'] as String?)?.trim();
      final main = (city != null && city.isNotEmpty) ? city : locality;
      if (main == null || main.isEmpty) return null;
      if (region != null && region.isNotEmpty && region != main) {
        return '$main, $region';
      }
      return main;
    } catch (_) {
      return null;
    }
  }

  static Future<Map<String, DayWeather>> fetchForecast({
    required double lat,
    required double lon,
  }) async {
    try {
      final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': '$lat',
        'longitude': '$lon',
        'current': 'weather_code,temperature_2m',
        'daily': 'weather_code,temperature_2m_max,temperature_2m_min',
        'timezone': 'auto',
        'forecast_days': '7',
      });
      final res = await http.get(uri).timeout(const Duration(seconds: 3));
      if (res.statusCode != 200) return const {};
      final map = jsonDecode(res.body) as Map<String, dynamic>;
      final current = map['current'] as Map<String, dynamic>?;
      final currentTemp = (current?['temperature_2m'] as num?)?.toDouble();
      final currentCode = (current?['weather_code'] as num?)?.toInt();

      final daily = map['daily'] as Map<String, dynamic>?;
      if (daily == null) return const {};
      final times = (daily['time'] as List<dynamic>?) ?? const [];
      final mins = (daily['temperature_2m_min'] as List<dynamic>?) ?? const [];
      final maxs = (daily['temperature_2m_max'] as List<dynamic>?) ?? const [];
      final codes = (daily['weather_code'] as List<dynamic>?) ?? const [];
      final out = <String, DayWeather>{};
      for (var i = 0; i < times.length; i++) {
        final dateKey = times[i].toString();
        final tMin = i < mins.length ? (mins[i] as num?)?.toDouble() ?? 18 : 18.0;
        final tMax = i < maxs.length ? (maxs[i] as num?)?.toDouble() ?? 24 : 24.0;
        final code = i < codes.length ? (codes[i] as num?)?.toInt() ?? 0 : 0;
        out[dateKey] = DayWeather(
          dateKey: dateKey,
          tempMin: tMin,
          tempMax: tMax,
          tempCurrent: i == 0 ? currentTemp : null,
          condition: _wmoLabel(i == 0 && currentCode != null ? currentCode : code),
        );
      }
      return out;
    } catch (_) {
      return const {};
    }
  }
}
