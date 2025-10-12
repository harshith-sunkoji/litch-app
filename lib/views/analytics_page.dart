// Dummy Analytics Screen
import 'package:flutter/material.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.analytics, size: 80, color: Colors.blue),
          SizedBox(height: 20),
          Text('Analytics Overview', style: TextStyle(fontSize: 20)),
        ],
      ),
    );
  }
}
