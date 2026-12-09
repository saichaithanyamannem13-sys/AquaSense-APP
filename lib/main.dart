
import 'package:flutter/material.dart';

void main() {
  runApp(const AquaSenseApp());
}

const navy = Color(0xFF071426);
const cardColor = Color(0xFF10243B);
const cyan = Color(0xFF00D4FF);

class AquaSenseApp extends StatelessWidget {
  const AquaSenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AquaSense',
      theme: ThemeData.dark(),
      home: const Dashboard(),
    );
  }
}

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: navy,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.water_drop, color: cyan, size: 34),
                  SizedBox(width: 10),
                  Text(
                    'AquaSense',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Spacer(),
                  Icon(Icons.notifications_active,
                      color: cyan, size: 25),
                ],
              ),
              const SizedBox(height: 28),
              const Text(
                'SMART WATER MANAGEMENT',
                style: TextStyle(
                  color: cyan,
                  fontSize: 11,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Welcome Back!',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 22),

              // Water level card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF123C5B), Color(0xFF10243B)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: cyan.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('TANK WATER LEVEL',
                        style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 18),
                    const Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('72%',
                            style: TextStyle(
                              fontSize: 52,
                              fontWeight: FontWeight.bold,
                              color: cyan,
                            )),
                        Padding(
                          padding: EdgeInsets.only(bottom: 12, left: 8),
                          child: Text('Tank capacity',
                              style: TextStyle(color: Colors.white70)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: const LinearProgressIndicator(
                        value: 0.72,
                        minHeight: 13,
                        backgroundColor: Color(0xFF294158),
                        valueColor: AlwaysStoppedAnimation(cyan),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('Water level is healthy',
                        style: TextStyle(color: Colors.greenAccent)),
                  ],
                ),
              ),

              const SizedBox(height: 25),
              const Text('SYSTEM OVERVIEW',
                  style: TextStyle(
                    color: cyan,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.bold,
                  )),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: infoCard(
                      Icons.water_pump,
                      'Pump Status',
                      'ON',
                      Colors.greenAccent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: infoCard(
                      Icons.cloud,
                      'Rain Sensor',
                      'Detected',
                      cyan,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: infoCard(
                      Icons.opacity,
                      'Water Quality',
                      'Clear',
                      Colors.greenAccent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: infoCard(
                      Icons.timer,
                      'Pump Runtime',
                      '02:35:10',
                      cyan,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),
              const Text('WATER MANAGEMENT',
                  style: TextStyle(
                    color: cyan,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.bold,
                  )),
              const SizedBox(height: 14),

              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.analytics, color: cyan, size: 30),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Water Usage History',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold)),
                          SizedBox(height: 5),
                          Text('Monitor your daily water consumption',
                              style: TextStyle(
                                  color: Colors.white60, fontSize: 12)),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios,
                        color: cyan, size: 16),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.notifications_active,
                        color: cyan, size: 30),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Smart Notifications',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold)),
                          SizedBox(height: 5),
                          Text('Stay updated about your water tank',
                              style: TextStyle(
                                  color: Colors.white60, fontSize: 12)),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios,
                        color: cyan, size: 16),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              const Center(
                child: Text(
                  'AquaSense • Intelligent Water Management',
                  style: TextStyle(color: Colors.white38, fontSize: 11),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget infoCard(
      IconData icon, String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: cyan, size: 27),
          const SizedBox(height: 13),
          Text(title,
              style: const TextStyle(
                  color: Colors.white60, fontSize: 12)),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 17,
              )),
        ],
      ),
    );
  }
}
