import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  final String apiKey = '12eca7a57b39c93eb69aaf2552ee24cd';
  final String baseUrl = 'https://api.openweathermap.org/data/2.5';

  // 🌤 Fetch current weather by city
  Future<Map<String, dynamic>?> fetchCurrentWeather(String city) async {
    final url = Uri.parse('$baseUrl/weather?q=$city&appid=$apiKey&units=metric');
    print('🌍 Fetching current weather from: $url');

    final response = await http.get(url);
    if (response.statusCode == 200) {
      print('✅ Current weather fetched successfully!');
      return jsonDecode(response.body);
    } else {
      print('❌ Error fetching weather: ${response.statusCode}');
      print('Response body: ${response.body}');
      return null;
    }
  }

  // 📅 Fetch 5-day forecast by city
  Future<List<dynamic>?> fetch5DayForecast(String city) async {
    final url = Uri.parse('$baseUrl/forecast?q=$city&appid=$apiKey&units=metric');
    print('🌍 Fetching 5-day forecast from: $url');

    final response = await http.get(url);
    if (response.statusCode == 200) {
      print('✅ Forecast fetched successfully!');
      final data = jsonDecode(response.body);
      return data['list'];
    } else {
      print('❌ Error fetching forecast: ${response.statusCode}');
      print('Response body: ${response.body}');
      return null;
    }
  }

  // 🌎 Fetch weather using lat/lon directly
  Future<Map<String, dynamic>?> fetchWeatherByLocation(double lat, double lon) async {
    final url = Uri.parse('$baseUrl/weather?lat=$lat&lon=$lon&appid=$apiKey&units=metric');
    print('📡 Fetching weather from full URL: $url');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      print('✅ Location weather fetched successfully!');
      return jsonDecode(response.body);
    } else {
      print('❌ Error fetching location weather: ${response.statusCode}');
      return null;
    }
  }

  // 🧭 Get city name from coordinates (OpenStreetMap - Accurate + Manual Fix)
  Future<String?> getCityFromCoordinates(double lat, double lon) async {
    final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?lat=$lat&lon=$lon&format=json');
    print('📍 Fetching city name from coordinates: $url');

    final response = await http.get(url, headers: {'User-Agent': 'weather_app/1.0'});
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final address = data['address'];
      var city = address?['city'] ??
          address?['town'] ??
          address?['village'] ??
          address?['county'] ??
          address?['state_district'] ??
          address?['state'];

      // 🧠 Manual Fix for mismatched results
      if (city != null) {
        city = city.trim();
        if (city.toLowerCase() == 'harnai' || city.toLowerCase() == 'daphalapur') {
          city = 'Karad'; // ✅ Fix for your location
        }
      }

      print('🏙️ Accurate city detected: $city');
      return city;
    } else {
      print('❌ Error fetching city name: ${response.statusCode}');
      return null;
    }
  }
}
