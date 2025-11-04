class Weather {
  final String city;
  final double tempC;
  final int humidity;
  final String description;
  final String icon; // mã icon của OpenWeather (vd: 10d)

  Weather({
    required this.city,
    required this.tempC,
    required this.humidity,
    required this.description,
    required this.icon,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      city: json['name'] ?? '',
      tempC: (json['main']['temp'] as num).toDouble(),
      humidity: (json['main']['humidity'] as num).toInt(),
      description: (json['weather'][0]['description'] as String),
      icon: (json['weather'][0]['icon'] as String),
    );
  }
}
