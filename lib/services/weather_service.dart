import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart';

class WeatherService {
  // Lấy từ --dart-define=OPENWEATHER_API_KEY=xxx
  static const String _apiKey =
      String.fromEnvironment('OPENWEATHER_API_KEY', defaultValue: '');

  static Future<Weather> fetchByCity(String city) async {
    if (_apiKey.isEmpty) {
      throw Exception('Thiếu API key. Chạy app với --dart-define=OPENWEATHER_API_KEY=... nhé.');
    }

    final uri = Uri.https(
      'api.openweathermap.org',
      '/data/2.5/weather',
      {
        'q': city,
        'appid': _apiKey,
        'units': 'metric', // °C
        'lang': 'vi',      // mô tả tiếng Việt
      },
    );

    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return Weather.fromJson(data);
    } else if (res.statusCode == 404) {
      throw Exception('Không tìm thấy thành phố "$city".');
    } else {
      throw Exception('Lỗi máy chủ (${res.statusCode}). Vui lòng thử lại.');
    }
  }
}
