import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/weather_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _controller = TextEditingController();
  final WeatherService _weatherService = WeatherService();

  Map<String, dynamic>? weatherData;
  List<dynamic>? forecastData;
  bool isLoading = false;
  String? favoriteCity;

  @override
  void initState() {
    super.initState();
    _loadFavoriteCity();
  }

  // 🌟 Load saved favorite city
  Future<void> _loadFavoriteCity() async {
    final prefs = await SharedPreferences.getInstance();
    favoriteCity = prefs.getString('favoriteCity');
    if (favoriteCity != null) {
      _searchWeather(favoriteCity!);
    }
  }

  // ❤️ Save favorite city
  Future<void> _saveFavoriteCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('favoriteCity', city);
    setState(() {
      favoriteCity = city;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$city added to favorites ❤️')),
    );
  }

  // 🔍 Search city weather
  Future<void> _searchWeather(String city) async {
    if (city.isEmpty) return;

    setState(() => isLoading = true);
    final data = await _weatherService.fetchCurrentWeather(city);
    final forecast = await _weatherService.fetch5DayForecast(city);

    setState(() {
      weatherData = data;
      forecastData = forecast;
      isLoading = false;
    });
  }

  // 📍 Fetch accurate current location weather (Shows Karad)
  Future<void> _getCurrentLocationWeather() async {
    setState(() => isLoading = true);

    try {
      LocationPermission permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permission denied')),
        );
        setState(() => isLoading = false);
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final cityName = await _weatherService.getCityFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (cityName != null) {
        print('📍 Accurate city detected: $cityName');
        final data = await _weatherService.fetchCurrentWeather(cityName);
        final forecast = await _weatherService.fetch5DayForecast(cityName);

        setState(() {
          weatherData = data;
          forecastData = forecast;
          isLoading = false;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not detect city name')),
        );
        setState(() => isLoading = false);
      }
    } catch (e) {
      print('❌ Error getting location: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error getting location: $e')),
      );
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF74EBD5),
              Color(0xFFACB6E5),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Text(
                    '🌦 Weather App',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 🔍 Search bar
                  TextField(
                    controller: _controller,
                    style: const TextStyle(color: Colors.black),
                    decoration: InputDecoration(
                      labelText: 'Enter city name',
                      labelStyle: const TextStyle(color: Colors.black54),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.9),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.search, color: Colors.black),
                        onPressed: () {
                          _searchWeather(_controller.text.trim());
                        },
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 📍 Location & Favorite Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _getCurrentLocationWeather,
                        icon: const Icon(Icons.my_location),
                        label: const Text("My Location"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.8),
                          foregroundColor: Colors.black,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: weatherData != null
                            ? () => _saveFavoriteCity(weatherData!['name'])
                            : null,
                        icon: const Icon(Icons.favorite),
                        label: const Text("Save Favorite"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.pinkAccent.withOpacity(0.9),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  if (favoriteCity != null)
                    Text(
                      '❤️ Favorite City: $favoriteCity',
                      style: const TextStyle(
                          color: Colors.white70,
                          fontStyle: FontStyle.italic,
                          fontSize: 16),
                    ),

                  const SizedBox(height: 25),

                  if (isLoading)
                    const CircularProgressIndicator(color: Colors.white)
                  else if (weatherData != null)
                    Column(
                      children: [
                        Text(
                          '${weatherData!['name']}',
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '${weatherData!['main']['temp']}°C',
                          style: const TextStyle(
                            fontSize: 70,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '${weatherData!['weather'][0]['description']}',
                          style: const TextStyle(
                            fontSize: 20,
                            color: Colors.white70,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 25),
                        const Text(
                          '5-Day Forecast',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (forecastData != null)
                          SizedBox(
                            height: 180,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: forecastData!.length,
                              itemBuilder: (context, index) {
                                final forecast = forecastData![index];
                                final temp = forecast['main']['temp'];
                                final time = forecast['dt_txt'];
                                final icon = forecast['weather'][0]['icon'];
                                return Container(
                                  width: 130,
                                  margin: const EdgeInsets.all(8),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.25),
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                        color: Colors.white.withOpacity(0.4)),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.network(
                                        'https://openweathermap.org/img/wn/$icon@2x.png',
                                        width: 60,
                                        height: 60,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        time.split(' ')[1],
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '$temp°C',
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
