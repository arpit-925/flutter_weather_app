import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';

import 'package:weather_app/components/weather_item.dart';
import 'package:weather_app/widgets/constants.dart';
import 'package:weather_app/ui/detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _cityController = TextEditingController();

  static const String _apiKey = '18f5c8a58fda4d5f92c65914251304';
  static const String _baseUrl = 'https://api.weatherapi.com/v1/forecast.json';

  String location = 'Mumbai';
  String currentWeatherStatus = '';
  String currentDate = '';

  int temperature = 0;
  int windSpeed = 0;
  int humidity = 0;
  int cloud = 0;

  bool isDay = true;
  bool isLoading = true;

  List hourlyWeatherForecast = [];
  List dailyWeatherForecast = [];

  @override
  void initState() {
    super.initState();
    fetchWeatherData(location);
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  // ✅ FIXED API FUNCTION
  Future<void> fetchWeatherData(String city) async {
    try {
      setState(() => isLoading = true);

      final response = await http.get(
        Uri.parse('$_baseUrl?key=$_apiKey&days=7&q=$city'),
      );

      if (response.statusCode != 200) {
        debugPrint('API ERROR: ${response.body}');
        setState(() => isLoading = false);
        return;
      }

      final data = json.decode(response.body);
      if (data['current'] == null) {
        debugPrint('Invalid API response');
        setState(() => isLoading = false);
        return;
      }

      final current = data['current'];
      final locationData = data['location'];

      setState(() {
        location = locationData['name'];
        currentWeatherStatus = current['condition']['text'];
        temperature = current['temp_c'].toInt();
        windSpeed = current['wind_kph'].toInt();
        humidity = current['humidity'];
        cloud = current['cloud'];
        isDay = current['is_day'] == 1;

        currentDate = DateFormat(
          'MMMMEEEEd',
        ).format(DateTime.parse(locationData['localtime']));

        dailyWeatherForecast = data['forecast']['forecastday'];
        hourlyWeatherForecast = dailyWeatherForecast[0]['hour'];

        isLoading = false;
      });
    } catch (e) {
      debugPrint('EXCEPTION: $e');
      setState(() => isLoading = false);
    }
  }

  /// 🌤 ICON WITH FALLBACK
  Widget weatherIcon({
    required String condition,
    required bool isDay,
    double size = 24,
  }) {
    final base = condition.replaceAll(' ', '').toLowerCase();
    final night = 'assets/${base}_night.png';
    final day = 'assets/$base.png';

    return Image.asset(
      isDay ? day : night,
      width: size,
      errorBuilder: (_, __, ___) => Image.asset(
        day,
        width: size,
        errorBuilder: (_, __, ___) =>
            Image.asset('assets/default.png', width: size),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Container(
              padding: const EdgeInsets.only(top: 70, left: 10, right: 10),
              color: Constants.primaryColor.withOpacity(.2),
              child: Column(
                children: [
                  _buildMainCard(size),
                  const SizedBox(height: 10),
                  _buildBottomSection(size),
                ],
              ),
            ),
    );
  }

  /// ================= MAIN CARD =================

  Widget _buildMainCard(Size size) {
    return Container(
      height: size.height * 0.65,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: Constants.linearGradientBlue,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildHeader(),
          weatherIcon(condition: currentWeatherStatus, isDay: isDay, size: 150),
          _buildTemperature(),
          Text(
            currentWeatherStatus,
            style: const TextStyle(color: Colors.white70, fontSize: 20),
          ),
          Text(currentDate, style: const TextStyle(color: Colors.white70)),
          const Divider(color: Colors.white70),
          _buildWeatherDetails(),
        ],
      ),
    );
  }

  /// ================= HEADER =================

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Image.asset('assets/menu.png', width: 35),
        Row(
          children: [
            Image.asset('assets/pin.png', width: 18),
            const SizedBox(width: 4),
            Text(location, style: const TextStyle(color: Colors.white)),
            IconButton(
              icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white),
              onPressed: _openSearchSheet,
            ),
          ],
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.asset('assets/profile.png', width: 35),
        ),
      ],
    );
  }

  Widget _buildTemperature() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          temperature.toString(),
          style: TextStyle(
            fontSize: 80,
            fontWeight: FontWeight.bold,
            foreground: Paint()..shader = Constants.temperatureShader,
          ),
        ),
        const Text('°', style: TextStyle(fontSize: 40)),
      ],
    );
  }

  Widget _buildWeatherDetails() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        WeatherItem(
          value: windSpeed,
          unit: 'Km/h',
          imageUrl: 'assets/windspeed.png',
        ),
        WeatherItem(
          value: humidity,
          unit: '%',
          imageUrl: 'assets/humidity.png',
        ),
        WeatherItem(value: cloud, unit: '%', imageUrl: 'assets/cloud.png'),
      ],
    );
  }

  /// ================= BOTTOM =================

  Widget _buildBottomSection(Size size) {
    return SizedBox(
      height: size.height * 0.22,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Today',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailPage(
                        dailyForecast: dailyWeatherForecast,
                        location: location,
                      ),
                    ),
                  );
                },
                child: const Text(
                  'Forecast',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Constants.tertiaryColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: hourlyWeatherForecast.length,
              itemBuilder: (context, index) {
                final hour = hourlyWeatherForecast[index];
                return Container(
                  width: 70,
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Text(hour['time'].substring(11, 16)),
                      weatherIcon(
                        condition: hour['condition']['text'],
                        isDay: hour['is_day'] == 1,
                      ),
                      Text('${hour['temp_c'].round()}°'),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// ================= SEARCH =================

  void _openSearchSheet() {
    _cityController.clear();

    showBarModalBottomSheet(
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: TextField(
            controller: _cityController,
            decoration: const InputDecoration(
              hintText: 'Enter city name',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (value) {
              if (value.isNotEmpty) {
                fetchWeatherData(value);
                Navigator.pop(context);
              }
            },
          ),
        );
      },
    );
  }
}
