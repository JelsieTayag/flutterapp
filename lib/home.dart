import 'package:flutter/material.dart';
import 'diary.dart';
import 'motivation.dart';
import 'weather.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: const Color.fromARGB(255, 177, 5, 162),
        child: Column(
          children: [
            const SizedBox(height: 40),
            Container(
              height: 150,
              width: double.infinity,
              color: const Color.fromARGB(255, 223, 131, 218),
            ),
            const CircleAvatar(
              radius: 40,
              backgroundColor: Colors.white,
              child: Icon(Icons.person, size: 50, color: Colors.black),
            ),
            const SizedBox(height: 40),
            _buildMenuButton(context, Icons.book, "DIARY", () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DiaryPage()),
              );
            }),
            const SizedBox(height: 20),
            _buildMenuButton(context, Icons.wb_sunny, "WEATHER", () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WeatherPage()),
              );
            }),

            const SizedBox(height: 20),
            _buildMenuButton(context, Icons.format_quote, "RANDOM QUOTE", () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DailyMotivationPage()),
              );
            }),
            const SizedBox(height: 20),
            _buildMenuButton(context, Icons.logout, "LOGOUT", () {
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
            }),
          ],
        ),
      ),
    );
  }

  static Widget _buildMenuButton(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onPressed,
  ) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 40),
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFD58ED1),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            Icon(icon, size: 30, color: Colors.black),
            const SizedBox(width: 20),
            Text(
              label,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
