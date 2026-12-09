
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const AquaSenseApp());
}

const navy = Color(0xFF071426);
const card = Color(0xFF10243B);
const cyan = Color(0xFF00D4FF);
const green = Color(0xFF43D99B);
const muted = Color(0xFF91A8BB);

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

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  final Random random = Random();
  Timer? timer;

  double water = 72;
  double turbidity = 22;
  double rainValue = 18;
  double usage = 0;

  bool demoMode = true;
  bool autoPump = true;
  bool pumpOn = false;
  bool raining = false;
  bool overflow = false;

  int runtime = 0;
  int tick = 0;

  final List<double> history = [55, 60, 58, 65, 62, 68, 72];

  @override
  void initState() {
    super.initState();
    updatePump();
    timer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => simulate(),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void updatePump() {
    if (overflow) {
      pumpOn = false;
    } else if (autoPump) {
      if (water <= 30) pumpOn = true;
      if (water >= 85) pumpOn = false;
    }
  }

  void simulate() {
    if (!mounted) return;

    setState(() {
      tick++;

      if (demoMode) {
        raining = random.nextInt(5) == 0;
        rainValue = raining ? 15 : 85;

        turbidity = (turbidity +
                (random.nextDouble() * 10 - 5))
            .clamp(0, 100);

        if (random.nextInt(12) == 0) {
          overflow = false;
        }
      }

      updatePump();

      if (pumpOn && !overflow) {
        water = min(100, water + 1.5);
      } else if (!pumpOn) {
        water = max(0, water - 0.4);
        usage += 0.4;
      }

      if (pumpOn) runtime += 3;

      if (tick % 2 == 0) {
        history.add(water);
        if (history.length > 12) {
          history.removeAt(0);
        }
      }

      updatePump();
    });
  }

  void changeWater(double value) {
    setState(() {
      demoMode = false;
      water = value;
      updatePump();
    });
  }

  void changeTurbidity(double value) {
    setState(() {
      demoMode = false;
      turbidity = value;
    });
  }

  void togglePump(bool value) {
    setState(() {
      autoPump = false;
      pumpOn = overflow ? false : value;
    });
  }

  String get runtimeText {
    final h = runtime ~/ 3600;
    final m = (runtime % 3600) ~/ 60;
    final s = runtime % 60;

    return '${h.toString().padLeft(2, '0')}:'
        '${m.toString().padLeft(2, '0')}:'
        '${s.toString().padLeft(2, '0')}';
  }

  String get waterStatus {
    if (water <= 30) return 'LOW WATER LEVEL';
    if (water >= 85) return 'TANK ALMOST FULL';
    return 'WATER LEVEL HEALTHY';
  }

  String get qualityStatus {
    if (turbidity >= 60) return 'CLOUDY';
    return 'CLEAR';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: navy,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              header(),
              const SizedBox(height: 25),
              welcome(),
              const SizedBox(height: 20),
              modeCard(),
              const SizedBox(height: 20),
              waterCard(),
              const SizedBox(height: 20),
              sectionTitle('SYSTEM OVERVIEW'),
              const SizedBox(height: 12),
              overviewGrid(),
              const SizedBox(height: 22),
              sectionTitle('PUMP MANAGEMENT'),
              const SizedBox(height: 12),
              pumpCard(),
              const SizedBox(height: 22),
              sectionTitle('MANUAL SENSOR CONTROLS'),
              const SizedBox(height: 12),
              manualControls(),
              const SizedBox(height: 22),
              sectionTitle('WATER USAGE HISTORY'),
              const SizedBox(height: 12),
              historyCard(),
              const SizedBox(height: 22),
              sectionTitle('SMART ALERTS'),
              const SizedBox(height: 12),
              alertsCard(),
              const SizedBox(height: 25),
              const Center(
                child: Text(
                  'AquaSense • Intelligent Water Management',
                  style: TextStyle(color: muted, fontSize: 11),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget header() {
    return Row(
      children: [
        const Icon(Icons.water_drop, color: cyan, size: 34),
        const SizedBox(width: 10),
        const Text(
          'AquaSense',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Spacer(),
        IconButton(
          onPressed: () {
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                backgroundColor: card,
                title: const Text('AquaSense Notifications'),
                content: Text(
                  alertsText,
                  style: const TextStyle(color: Colors.white70),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('CLOSE'),
                  )
                ],
              ),
            );
          },
          icon: const Icon(
            Icons.notifications_active,
            color: cyan,
          ),
        ),
      ],
    );
  }

  Widget welcome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text(
          'SMART WATER MANAGEMENT',
          style: TextStyle(
            color: cyan,
            fontSize: 11,
            letterSpacing: 2,
          ),
        ),
        SizedBox(height: 7),
        Text(
          'Welcome Back!',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget modeCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Icon(Icons.sync, color: cyan, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Automatic Demo Mode',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  demoMode ? 'Readings update automatically'
                      : 'Manual sensor controls enabled',
                  style: const TextStyle(
                    color: muted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: demoMode,
            activeColor: cyan,
            onChanged: (value) {
              setState(() => demoMode = value);
            },
          ),
        ],
      ),
    );
  }

  Widget waterCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF123C5B), card],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: cyan.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'TANK WATER LEVEL',
            style: TextStyle(color: muted, letterSpacing: 1),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${water.toStringAsFixed(0)}%',
                style: const TextStyle(
                  fontSize: 49,
                  fontWeight: FontWeight.bold,
                  color: cyan,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 12, left: 8),
                child: Text(
                  'Tank capacity',
                  style: TextStyle(color: muted),
                ),
              ),
            ],
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: water / 100,
              minHeight: 13,
              backgroundColor: const Color(0xFF294158),
              valueColor: const AlwaysStoppedAnimation(cyan),
            ),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              const Icon(Icons.info_outline, color: cyan, size: 17),
              const SizedBox(width: 7),
              Text(
                waterStatus,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: cyan,
        letterSpacing: 1.5,
        fontWeight: FontWeight.bold,
        fontSize: 13,
      ),
    );
  }

  Widget overviewGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: infoCard(
                Icons.power,
                'Pump',
                pumpOn ? 'ON' : 'OFF',
                pumpOn ? green : Colors.orangeAccent,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: infoCard(
                Icons.cloud,
                'Rain',
                raining ? 'Detected' : 'No Rain',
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
                qualityStatus,
                turbidity >= 60
                    ? Colors.orangeAccent : green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: infoCard(
                Icons.timer,
                'Pump Runtime',
                runtimeText,
                cyan,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget infoCard(
      IconData icon, String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: cyan, size: 27),
          const SizedBox(height: 12),
          Text(title,
              style: const TextStyle(color: muted, fontSize: 11)),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget pumpCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.power_settings_new,
                  color: cyan, size: 30),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Water Pump',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      pumpOn ? 'Currently running' : 'Currently stopped',
                      style: const TextStyle(
                        color: muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: autoPump,
                activeColor: cyan,
                onChanged: (value) {
                  setState(() {
                    autoPump = value;
                    updatePump();
                  });
                },
              ),
            ],
          ),
          const Divider(color: Colors.white12),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Automatic pump control',
                  style: TextStyle(color: muted, fontSize: 12),
                ),
              ),
              Text(
                autoPump ? 'AUTO' : 'MANUAL',
                style: const TextStyle(
                  color: cyan,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          if (!autoPump)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Pump ON / OFF'),
              subtitle: const Text(
                'Overflow protection always stops pump',
                style: TextStyle(color: muted, fontSize: 10),
              ),
              value: pumpOn,
              activeColor: green,
              onChanged: togglePump,
            ),
        ],
      ),
    );
  }

  Widget manualControls() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Water Level',
              style: TextStyle(fontWeight: FontWeight.bold)),
          Slider(
            value: water,
            min: 0,
            max: 100,
            activeColor: cyan,
            onChanged: demoMode ? null : changeWater,
          ),
          Text(
            '${water.toStringAsFixed(0)}%',
            style: const TextStyle(color: cyan),
          ),
          const Divider(color: Colors.white12),
          const Text('Turbidity / Cloudiness',
              style: TextStyle(fontWeight: FontWeight.bold)),
          Slider(
            value: turbidity,
            min: 0,
            max: 100,
            activeColor: cyan,
            onChanged: demoMode ? null : changeTurbidity,
          ),
          Text(
            '${turbidity.toStringAsFixed(0)}% cloudiness',
            style: const TextStyle(color: cyan),
          ),
          const Divider(color: Colors.white12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Rain detected'),
            value: raining,
            activeColor: cyan,
            onChanged: demoMode
                ? null
                : (value) => setState(() {
                      raining = value;
                      rainValue = value ? 15 : 85;
                    }),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Tank overflow'),
            subtitle: const Text(
              'Activating this stops the pump',
              style: TextStyle(color: muted, fontSize: 10),
            ),
            value: overflow,
            activeColor: Colors.redAccent,
            onChanged: demoMode
                ? null
                : (value) => setState(() {
                      overflow = value;
                      updatePump();
                    }),
          ),
          if (demoMode)
            const Text(
              'Turn off Automatic Demo Mode to use manual controls.',
              style: TextStyle(color: muted, fontSize: 11),
            ),
        ],
      ),
    );
  }

  Widget historyCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tank level trend',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          const Text(
            'Recent simulated readings',
            style: TextStyle(color: muted, fontSize: 11),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 140,
            width: double.infinity,
            child: CustomPaint(
              painter: HistoryPainter(List<double>.from(history)),
            ),
          ),
          const Divider(color: Colors.white12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Estimated usage',
                  style: TextStyle(color: muted)),
              Text(
                '${usage.toStringAsFixed(1)} L',
                style: const TextStyle(
                  color: cyan,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  usage = 0;
                  history.clear();
                  history.add(water);
                });
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Reset demo history'),
            ),
          ),
        ],
      ),
    );
  }

  String get alertsText {
    final messages = <String>[];

    if (overflow) messages.add('OVERFLOW: Pump stopped.');
    if (water <= 30) messages.add('LOW WATER LEVEL.');
    if (turbidity >= 60) messages.add('WARNING: Cloudy water.');
    if (messages.isEmpty) messages.add('All systems normal.');

    return messages.join('\n\n');
  }

  Widget alertsCard() {
    final warning = overflow || water <= 30 || turbidity >= 60;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: warning
              ? Colors.orangeAccent.withOpacity(0.5)
              : green.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            warning ? Icons.warning_amber : Icons.check_circle,
            color: warning ? Colors.orangeAccent : green,
            size: 30,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              alertsText,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class HistoryPainter extends CustomPainter {
  final List<double> values;

  HistoryPainter(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.white12
      ..strokeWidth = 1;

    for (int i = 0; i < 4; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (values.length < 2) return;

    final path = Path();
    final step = size.width / (values.length - 1);

    for (int i = 0; i < values.length; i++) {
      final x = i * step;
      final y = size.height -
          (values[i].clamp(0, 100) / 100 * size.height);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final paint = Paint()
      ..color = cyan
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, paint);

    final dotPaint = Paint()..color = cyan;
    final lastY = size.height -
        (values.last.clamp(0, 100) / 100 * size.height);

    canvas.drawCircle(
      Offset(size.width, lastY),
      5,
      dotPaint,
    );
  }

  @override
  bool shouldRepaint(covariant HistoryPainter oldDelegate) => true;
}
