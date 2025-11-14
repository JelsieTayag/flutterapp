import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  String city = 'Loading...';
  String temperature = '--';
  String condition = '--';
  int humidity = 0;
  String dateStr = '';
  List<dynamic> forecast = [];
  double? latitude;
  double? longitude;

  static const String _apiKey = '5f5a825b065948e8c6c3e92121d0295e';

  @override
  void initState() {
    super.initState();
    _requestLocationAndFetchWeather();
  }

  Future<void> _requestLocationAndFetchWeather() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        // Permissions are permanently denied, fallback to default city
        if (mounted) {
          setState(() {
            city = 'Capas';
          });
        }
        await _fetchWeather();
        return;
      }

      if (permission == LocationPermission.denied) {
        // Still denied
        if (mounted) {
          setState(() {
            city = 'Capas';
          });
        }
        await _fetchWeather();
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      latitude = position.latitude;
      longitude = position.longitude;
      await _fetchWeather();
    } catch (e) {
      // On any error, fallback to default city
      if (mounted) {
        setState(() {
          city = 'Capas';
        });
      }
      await _fetchWeather();
    }
  }

  Future<void> _fetchWeather() async {
    final String url;
    if (latitude != null && longitude != null) {
      url =
          'https://api.openweathermap.org/data/2.5/forecast?lat=$latitude&lon=$longitude&units=metric&appid=$_apiKey';
    } else {
      url =
          'https://api.openweathermap.org/data/2.5/forecast?q=${Uri.encodeComponent(city)}&units=metric&appid=$_apiKey';
    }

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (!mounted) return;
        setState(() {
          final list = data['list'] as List<dynamic>? ?? [];
          forecast = list;

          if (list.isNotEmpty) {
            final first = list[0] as Map<String, dynamic>;
            final main = first['main'] as Map<String, dynamic>?;
            final weather =
                (first['weather'] as List<dynamic>?)?.first
                    as Map<String, dynamic>?;

            if (main != null) {
              final tempVal = main['temp'] as num?;
              if (tempVal != null) {
                temperature = tempVal.toDouble().toStringAsFixed(0);
              }
              final hum = main['humidity'] as num?;
              if (hum != null) humidity = hum.toInt();
            }

            if (weather != null) {
              condition = weather['main'] as String? ?? condition;
            }
          }

          final cityName =
              (data['city'] as Map<String, dynamic>?)?['name'] as String?;
          if (cityName != null && cityName.isNotEmpty) city = cityName;

          dateStr = DateFormat('MMMM dd, EEEE').format(DateTime.now());
        });
      } else {
        // Non-200 - ignore for now
      }
    } catch (e) {
      // network / parsing error - ignore for now
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFB03382),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 10),
            const Text(
              '@WEATHER FORECAST',
              style: TextStyle(
                fontSize: 18,
                letterSpacing: 1.5,
                color: Colors.black,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 20),

            // City
            Text(
              (city.isNotEmpty && city != 'Loading...') ? city : 'Arowwai City',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 10),

            // Date/time centered
            Text(
              dateStr,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 8),

            // Main temperature inside blue rounded box
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF0B7AC7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        temperature == '--' ? '—' : '$temperature°C',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 48,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        condition == '--' ? '—' : condition,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 18),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.water_drop, color: Colors.white),
                      const SizedBox(height: 6),
                      Text(
                        '$humidity%',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // HOURLY WEATHER CARD
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF0B7AC7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Hourly Forecast',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(children: _buildHourlyItems()),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // WEEKLY FORECAST CARD
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF0B7AC7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Weekly Forecast',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 250,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: Column(children: _buildDailyItems()),
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // HOME BUTTON
            GestureDetector(
              onTap: () => Navigator.of(context).maybePop(),
              child: Container(
                width: 70,
                height: 70,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.pinkAccent,
                ),
                child: const Icon(
                  Icons.home_outlined,
                  size: 35,
                  color: Colors.black,
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildHourlyItems() {
    if (forecast.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.only(right: 12.0),
          child: _HourItem(time: 'Now', temp: '28°'),
        ),
        Padding(
          padding: EdgeInsets.only(right: 12.0),
          child: _HourItem(time: '10 AM', temp: '28°'),
        ),
        Padding(
          padding: EdgeInsets.only(right: 12.0),
          child: _HourItem(time: '11 AM', temp: '29°'),
        ),
      ];
    }

    final count = forecast.length >= 6 ? 6 : forecast.length;
    return List<Widget>.generate(count, (index) {
      final item = forecast[index] as Map<String, dynamic>;
      final dtTxt = item['dt_txt'] as String?;
      DateTime dt = DateTime.now();
      if (dtTxt != null && dtTxt.isNotEmpty) dt = DateTime.parse(dtTxt);
      final timeTxt = index == 0 ? 'Now' : DateFormat('h a').format(dt);
      final tempVal =
          ((item['main'] as Map<String, dynamic>?)?['temp'] as num?)?.toInt() ??
          0;
      return Padding(
        padding: const EdgeInsets.only(right: 12.0),
        child: _HourItem(time: timeTxt, temp: '$tempVal°'),
      );
    });
  }

  List<Widget> _buildDailyItems() {
    if (forecast.isEmpty) {
      return const [
        _DayItem(day: 'Today', rain: '40%', low: 21, high: 31),
        _DayItem(day: 'Tuesday', rain: '40%', low: 21, high: 31),
        _DayItem(day: 'Wednesday', rain: '40%', low: 21, high: 30),
      ];
    }

    final items = <Widget>[];
    for (var i = 0; i < 5; i++) {
      final idx = (i * 8) < forecast.length ? (i * 8) : (forecast.length - 1);
      final item = forecast[idx] as Map<String, dynamic>;
      final dtTxt = (item['dt_txt'] as String?) ?? '';
      final dateOnly = dtTxt.split(' ').first;
      final main = item['main'] as Map<String, dynamic>?;
      final high = (main?['temp_max'] as num?)?.toInt() ?? 0;
      final low = (main?['temp_min'] as num?)?.toInt() ?? 0;
      final pop = (item['pop'] as num?) ?? 0;
      final rainPct = (pop * 100).toInt();
      items.add(
        _DayItem(
          day: i == 0 ? 'Today' : dateOnly,
          rain: '$rainPct%',
          low: low,
          high: high,
        ),
      );
    }
    return items;
  }
}

class _HourItem extends StatelessWidget {
  final String time;
  final String temp;

  const _HourItem({required this.time, required this.temp});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.cloud, color: Colors.white),
        const SizedBox(height: 5),
        Text(time, style: const TextStyle(color: Colors.white)),
        Text(temp, style: const TextStyle(color: Colors.white)),
      ],
    );
  }
}

class _DayItem extends StatelessWidget {
  final String day;
  final String rain;
  final int low;
  final int high;

  const _DayItem({
    required this.day,
    required this.rain,
    required this.low,
    required this.high,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(day, style: const TextStyle(color: Colors.white, fontSize: 16)),
          Row(
            children: [
              const Icon(Icons.cloud, color: Colors.white),
              const SizedBox(width: 5),
              Text(rain, style: const TextStyle(color: Colors.white)),
            ],
          ),
          SizedBox(
            width: 120,
            child: Slider(
              value: (high - low).toDouble(),
              min: 0,
              max: 40,
              onChanged: (v) {},
              activeColor: Colors.orange,
              inactiveColor: Colors.white24,
            ),
          ),
          Text('$low°', style: const TextStyle(color: Colors.white)),
          Text('  $high°', style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}
