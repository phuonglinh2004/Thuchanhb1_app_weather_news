import 'package:flutter/material.dart';
import '../models/weather.dart';

class WeatherCard extends StatelessWidget {
  final Weather weather;
  const WeatherCard({super.key, required this.weather});

  @override
  Widget build(BuildContext context) {
    final iconUrl = 'https://openweathermap.org/img/wn/${weather.icon}@2x.png';
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Image.network(iconUrl, width: 64, height: 64),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(weather.city,
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text('Nhiệt độ: ${weather.tempC.toStringAsFixed(1)}°C'),
                  Text('Độ ẩm: ${weather.humidity}%'),
                  Text('Mô tả: ${weather.description[0].toUpperCase()}${weather.description.substring(1)}'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
