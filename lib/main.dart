import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple)),
      home: const MyHomePage(title: 'Weather App'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final TextEditingController _cityController = TextEditingController(text: 'London');
  WeatherModel? _weather;
  bool _loading = false;
  String? _error;

  Future<WeatherModel> fetchWeather(String city) async{
    final apiKey = '9d31aac4c414419a91cb8b6c51363433';
    final url = Uri.parse('https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric&lang=pt_br');
    final response = await http.get(url);

    if (response.statusCode == 200){
      return WeatherModel.fromJson(jsonDecode(response.body));
    } else{
      throw Exception('Falha ao carregar o clima: ${response.statusCode}');
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,

        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: 
          [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: TextField(
                controller: _cityController,
                decoration: const InputDecoration(labelText: 'Cidade (ex: London)'),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () async{
                final city = _cityController.text.trim();
                setState((){ _loading = true; _error = null; _weather = null; });
                try{
                  final w = await fetchWeather(city);
                  setState((){ _weather = w; });
                } catch (e){
                  setState((){ _error = e.toString(); });
                } finally{
                  setState((){ _loading = false; });
                }
              },
              child: const Text('Buscar clima'),
            ),
            const SizedBox(height: 20),
            if (_loading) const CircularProgressIndicator(),
            if (_error != null) Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            ),
            if (_weather != null) Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_weather!.icon.isNotEmpty) Image.network(
                    'https://openweathermap.org/img/wn/${_weather!.icon}@2x.png',
                    width: 64,
                    height: 64,
                    errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Cidade: ${_weather!.name}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('Temperatura: ${_weather!.temp} °C'),
                      Text('Umidade: ${_weather!.humidity} %'),
                      Text('Descrição: ${_weather!.description}'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

}

class WeatherModel {
  final String name;
  final double temp;
  final String description;
  final int humidity;
  final String icon;

  WeatherModel({required this.name, required this.temp, required this.description, required this.humidity, required this.icon});

  factory WeatherModel.fromJson(Map<String, dynamic> json){
    final name = json['name'] ?? '';
    final temp = (json['main'] != null && json['main']['temp'] != null) ? (json['main']['temp'] as num).toDouble() : 0.0;
    String description = '';
    String icon = '';
    if (json['weather'] != null && json['weather'] is List && json['weather'].isNotEmpty){
      description = json['weather'][0]['description'] ?? '';
      icon = json['weather'][0]['icon'] ?? '';
    }
    final humidity = (json['main'] != null && json['main']['humidity'] != null) ? (json['main']['humidity'] as num).toInt() : 0;
    return WeatherModel(name: name, temp: temp, description: description, humidity: humidity, icon: icon);
  }
}
