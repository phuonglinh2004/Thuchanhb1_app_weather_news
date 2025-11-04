import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/weather.dart';
import 'services/weather_service.dart';
import 'widgets/weather_card.dart';

void main() {
  runApp(const WeatherNewsApp());
}

class WeatherNewsApp extends StatelessWidget {
  const WeatherNewsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tin tức Thời tiết',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const WeatherHomePage(),
    );
  }
}

class WeatherHomePage extends StatefulWidget {
  const WeatherHomePage({super.key});

  @override
  State<WeatherHomePage> createState() => _WeatherHomePageState();
}

class _WeatherHomePageState extends State<WeatherHomePage> {
  final TextEditingController _controller = TextEditingController();
  Future<Weather?>? _futureWeather;
  String? _lastCity; // để hiển thị lại khi mở app

  @override
  void initState() {
    super.initState();
    _loadLastCityThenFetch();
  }

  Future<void> _loadLastCityThenFetch() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('last_city');
    if (saved != null && saved.isNotEmpty) {
      setState(() {
        _lastCity = saved;
        _controller.text = saved;
        _futureWeather = _fetchAndSave(saved);
      });
    }
  }

  Future<Weather?> _fetchAndSave(String city) async {
    try {
      final w = await WeatherService.fetchByCity(city);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('last_city', city);
      return w;
    } catch (e) {
      // ném tiếp để FutureBuilder biết là lỗi
      rethrow;
    }
  }

  void _onSearch() {
    final city = _controller.text.trim();
    if (city.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập tên thành phố.')),
      );
      return;
    }
    setState(() {
      _futureWeather = _fetchAndSave(city);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Công cụ "Tin tức Thời tiết"'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ô nhập & nút
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      labelText: 'Nhập tên thành phố (vd: Ho Chi Minh)',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _onSearch(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _onSearch,
                  child: const Text('Xem'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // FutureBuilder hiển thị trạng thái
            Expanded(
              child: FutureBuilder<Weather?>(
                future: _futureWeather,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return _ErrorView(
                      message: snapshot.error.toString(),
                      onRetry: _onSearch,
                    );
                  }
                  if (!snapshot.hasData) {
                    return Center(
                      child: Text(
                        _lastCity == null
                            ? 'Hãy nhập tên thành phố để xem thời tiết.'
                            : 'Không có dữ liệu. Hãy thử lại.',
                      ),
                    );
                  }

                  final weather = snapshot.data!;
                  return ListView(
                    children: [
                      WeatherCard(weather: weather),
                      const SizedBox(height: 12),
                      // Bạn có thể mở rộng “tin tức thời tiết” ở đây (ví dụ: gợi ý áo mưa/ô…)
                      _TipBanner(tempC: weather.tempC, desc: weather.description),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.error_outline, size: 48),
        const SizedBox(height: 8),
        Text(
          'Đã xảy ra lỗi:\n$message',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        ElevatedButton(onPressed: onRetry, child: const Text('Thử lại')),
      ]),
    );
  }
}

class _TipBanner extends StatelessWidget {
  final double tempC;
  final String desc;
  const _TipBanner({required this.tempC, required this.desc});

  @override
  Widget build(BuildContext context) {
    final tips = <String>[];
    if (tempC >= 35) tips.add('Nắng nóng, nhớ uống nhiều nước!');
    if (desc.toLowerCase().contains('mưa')) tips.add('Có mưa, mang áo mưa/ô nhé!');
    if (tips.isEmpty) tips.add('Chúc bạn một ngày tốt lành!');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.tips_and_updates_outlined),
            const SizedBox(width: 8),
            Expanded(child: Text(tips.join(' '))),
          ],
        ),
      ),
    );
  }
}
