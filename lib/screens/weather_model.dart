class WeatherModel {
  final String city;
  final double temperature;
  final String description;

  WeatherModel({
    required this.city,
    required this.temperature,
    required this.description,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      city: json['name'],
      // Exemplo convertendo de Kelvin para Celsius (- 273.15)
      temperature: (json['main']['temp'] as num).toDouble() - 273.15,
      description: json['weather'][0]['description'],
    );
  }
}
