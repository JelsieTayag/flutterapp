import 'package:flutter/material.dart';

class DailyMotivationPage extends StatefulWidget {
  const DailyMotivationPage({super.key});

  @override
  State<DailyMotivationPage> createState() => _DailyMotivationPageState();
}

class _DailyMotivationPageState extends State<DailyMotivationPage> {
  final List<Map<String, String>> quotes = [
    {
      "quote": "Success is not final, failure is not fatal.",
      "author": "Winston Churchill",
    },
    {
      "quote": "The best way to predict the future is to create it.",
      "author": "Peter Drucker",
    },
    {
      "quote": "Do what you can, with what you have, where you are.",
      "author": "Theodore Roosevelt",
    },
    {"quote": "Dream big. Start small. Act now.", "author": "Robin Sharma"},
    {
      "quote": "Don't watch the clock; do what it does. Keep going.",
      "author": "Sam Levenson",
    },
    {
      "quote": "Believe you can and you're halfway there.",
      "author": "Theodore Roosevelt",
    },
  ];

  late Map<String, String> currentQuote;

  @override
  void initState() {
    super.initState();
    currentQuote = quotes.first;
  }

  void getNewQuote() {
    setState(() {
      quotes.shuffle();
      currentQuote = quotes.first;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: getNewQuote, // tap anywhere to get new quote
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFD58ED1), Color(0xFF7B5BA9)],
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(height: 50),

                // Title
                const Text(
                  "Daily Motivation",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),

                // Quote Display
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30.0),
                  child: Column(
                    children: [
                      Text(
                        '"${currentQuote['quote']}"',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontStyle: FontStyle.italic,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "— ${currentQuote['author']}",
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),

                // Button to get new quote
                ElevatedButton(
                  onPressed: getNewQuote,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    "Get New Quote",
                    style: TextStyle(color: Colors.white),
                  ),
                ),

                // Home Button
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: IconButton(
                    icon: const Icon(Icons.home, size: 40, color: Colors.black),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
