
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() {
  runApp(const AquaSenseApp());
}

const Color bg = Color(0xFF07111F);
const Color panel = Color(0xFF101F32);
const Color cyan = Color(0xFF20D9F3);
const Color muted = Color(0xFF8FA6BD);

class AquaSenseApp extends StatelessWidget {
  const AquaSenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AquaSense',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(
          primary: cyan,
          secondary: cyan,
          surface: panel,
        ),
        sliderTheme: const SliderThemeData(
          activeTrackColor: cyan,
          thumbColor: cyan,
          inactiveTrackColor: Color(0xFF294057),
        ),
        useMaterial3: true,
      ),
      home: const Dashboard(),
    );
  }
}

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard>
    with SingleTickerProviderStateMixin {
  late AnimationController waveController;
  Timer? timer;

  bool demoMode = true;
  bool autoPump = true;
  bool pumpOn = false;
  bool raining = false;
  bool overflow = false;

  double water = 72;
  double turbidity = 25;
  double usage = 0;
  int runtime = 0;

  final math.Random random = math.Random();
  final List<double> history = [65, 68, 66, 70, 72, 69, 73, 72, 75, 72, 74, 72];

  @override
  void initState() {
    super.initState();

    waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) return;

      setState(() {
        if (demoMode) {
          water = (water + random.nextDouble() * 6 - 3).clamp(5, 100);
          turbidity = (turbidity + random.nextDouble() * 8 - 4).clamp(0, 100);
          raining = random.nextInt(5) == 0;
        }

        if (autoPump) {
          if (water <= 30 && !overflow) {
            pumpOn = true;
          } else if (water >= 85 || overflow) {
            pumpOn = false;
          }
        }

        if (overflow) {
          pumpOn = false;
        }

        if (pumpOn) {
          runtime += 3;
          if (demoMode) {
            water = (water + 1.5).clamp(0, 100);
          }
        } else if (demoMode) {
          usage += random.nextDouble() * 0.5;
          water = (water - 0.5).clamp(0, 100);
        }

        history.add(water);
        if (history.length > 12) {
          history.removeAt(0);
        }
      });
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    waveController.dispose();
    super.dispose();
  }

  String get runtimeText {
    final h = runtime ~/ 3600;
    final m = (runtime % 3600) ~/ 60;
    final s = runtime % 60;
    return '${h.toString().padLeft(2, '0')}:'
        '${m.toString().padLeft(2, '0')}:'
        '${s.toString().padLeft(2, '0')}';
  }

  void togglePump() {
    setState(() {
      if (overflow) {
        pumpOn = false;
      } else {
        pumpOn = !pumpOn;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            header(),
            const SizedBox(height: 20),
            modeCard(),
            const SizedBox(height: 18),
            waterCard(),
            const SizedBox(height: 16),
            overviewGrid(),
            const SizedBox(height: 16),
            pumpCard(),
            const SizedBox(height: 16),
            if (!demoMode) manualControls(),
            if (!demoMode) const SizedBox(height: 16),
            historyCard(),
            const SizedBox(height: 16),
            runtimeCard(),
            const SizedBox(height: 16),
            alertsCard(),
            const SizedBox(height: 22),
            footer(),
          ],
        ),
      ),
    );
  }

  Widget header() {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.asset(
            'assets/aquasense_logo.png',
            width: 58,
            height: 58,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: panel,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.water_drop, color: cyan, size: 34),
            ),
          ),
        ),
        const SizedBox(width: 13),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AquaSense',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              Text(
                'SMART WATER MANAGEMENT',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 2,
                  color: muted,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFF123B3C),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            children: [
              Icon(Icons.circle, size: 8, color: Colors.greenAccent),
              SizedBox(width: 6),
              Text('ONLINE', style: TextStyle(fontSize: 10)),
            ],
          ),
        ),
      ],
    );
  }

  Widget modeCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF12334A), Color(0xFF102238)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cyan.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.tune, color: cyan, size: 27),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  demoMode ? 'Automatic Demo Mode' : 'Manual Control Mode',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Switch between demo and manual control',
                  style: TextStyle(color: muted, fontSize: 11),
                ),
              ],
            ),
          ),
          Switch(
            value: demoMode,
            activeColor: cyan,
            onChanged: (value) {
              setState(() {
                demoMode = value;
                if (!value) {
                  pumpOn = false;
                }
              });
            },
          ),
        ],
      ),
    );
  }

  Widget waterCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: cyan.withOpacity(0.13)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.water_drop, color: cyan),
              SizedBox(width: 8),
              Text(
                'Tank Water Level',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Spacer(),
              Icon(Icons.waves, color: muted),
            ],
          ),
          const SizedBox(height: 18),
          Center(
            child: AnimatedBuilder(
              animation: waveController,
              builder: (context, child) {
                return CustomPaint(
                  size: const Size(220, 220),
                  painter: WaterTankPainter(
                    level: water,
                    animation: waveController.value,
                  ),
                  child: SizedBox(
                    width: 220,
                    height: 220,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${water.toStringAsFixed(0)}%',
                            style: const TextStyle(
                              fontSize: 38,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'WATER LEVEL',
                            style: TextStyle(
                              color: muted,
                              fontSize: 10,
                              letterSpacing: 2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Tank capacity', style: TextStyle(color: muted)),
              Text(
                '${(water * 7.854).toStringAsFixed(1)} / 785.4 L',
                style: const TextStyle(
                  color: cyan,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: water / 100,
              minHeight: 9,
              backgroundColor: const Color(0xFF263B50),
              valueColor: const AlwaysStoppedAnimation(cyan),
            ),
          ),
        ],
      ),
    );
  }

  Widget overviewGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.55,
      children: [
        smallCard(
          'Turbidity',
          '${turbidity.toStringAsFixed(0)}%',
          Icons.opacity,
          turbidity >= 60 ? Colors.orangeAccent : cyan,
          turbidity >= 60 ? 'Cloudy water' : 'Clear reading',
        ),
        smallCard(
          'Rain Status',
          raining ? 'Detected' : 'No Rain',
          Icons.cloud,
          raining ? Colors.lightBlueAccent : muted,
          'Rain sensor',
        ),
        smallCard(
          'Overflow',
          overflow ? 'WARNING' : 'Normal',
          Icons.warning_amber_rounded,
          overflow ? Colors.redAccent : Colors.greenAccent,
          'Tank protection',
        ),
        smallCard(
          'Water Usage',
          '${usage.toStringAsFixed(1)} L',
          Icons.water,
          cyan,
          'Estimated usage',
        ),
      ],
    );
  }

  Widget smallCard(
    String title,
    String value,
    IconData icon,
    Color color,
    String subtitle,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(color: muted, fontSize: 12),
                ),
              ),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            subtitle,
            style: const TextStyle(color: muted, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget pumpCard() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: cyan.withOpacity(0.13)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.power_settings_new,
                color: pumpOn ? Colors.greenAccent : muted,
                size: 28,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Water Pump',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Pump operating status',
                      style: TextStyle(color: muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: pumpOn
                      ? Colors.green.withOpacity(0.15)
                      : Colors.red.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  pumpOn ? 'RUNNING' : 'STOPPED',
                  style: TextStyle(
                    color: pumpOn ? Colors.greenAccent : Colors.redAccent,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 28, color: Color(0xFF263B50)),
          Row(
            children: [
              const Text('Control mode', style: TextStyle(color: muted)),
              const Spacer(),
              ChoiceChip(
                label: const Text('AUTO'),
                selected: autoPump,
                selectedColor: cyan.withOpacity(0.25),
                onSelected: (value) {
                  setState(() {
                    autoPump = true;
                    if (water <= 30 && !overflow) pumpOn = true;
                    if (water >= 85 || overflow) pumpOn = false;
                  });
                },
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('MANUAL'),
                selected: !autoPump,
                selectedColor: cyan.withOpacity(0.25),
                onSelected: (value) {
                  setState(() {
                    autoPump = false;
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 14),
          AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              onPressed: autoPump ? null : togglePump,
              style: FilledButton.styleFrom(
                backgroundColor:
                    pumpOn ? Colors.redAccent : const Color(0xFF087F9B),
                disabledBackgroundColor: const Color(0xFF263B50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: Icon(
                pumpOn ? Icons.stop_circle : Icons.play_circle_fill,
              ),
              label: Text(
                autoPump
                    ? 'AUTOMATIC CONTROL ACTIVE'
                    : pumpOn
                        ? 'STOP PUMP'
                        : 'START PUMP',
              ),
            ),
          ),
          if (overflow)
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text(
                'Pump disabled: overflow detected!',
                style: TextStyle(color: Colors.redAccent, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  Widget manualControls() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.settings, color: cyan),
              SizedBox(width: 8),
              Text(
                'Manual Sensor Controls',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Water level'),
              Text('${water.toStringAsFixed(0)}%', style: const TextStyle(color: cyan)),
            ],
          ),
          Slider(
            value: water,
            min: 0,
            max: 100,
            onChanged: (value) => setState(() => water = value),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Turbidity'),
              Text('${turbidity.toStringAsFixed(0)}%', style: const TextStyle(color: cyan)),
            ],
          ),
          Slider(
            value: turbidity,
            min: 0,
            max: 100,
            onChanged: (value) => setState(() => turbidity = value),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Rain detected'),
            secondary: const Icon(Icons.cloud, color: cyan),
            value: raining,
            activeColor: cyan,
            onChanged: (value) => setState(() => raining = value),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Overflow detected'),
            secondary: const Icon(Icons.warning_amber, color: Colors.orange),
            value: overflow,
            activeColor: cyan,
            onChanged: (value) {
              setState(() {
                overflow = value;
                if (overflow) pumpOn = false;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget historyCard() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.show_chart, color: cyan),
              SizedBox(width: 8),
              Text(
                'Water Level History',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 5),
          const Text(
            'Recent readings • Demo history',
            style: TextStyle(color: muted, fontSize: 11),
          ),
          const SizedBox(height: 15),
          SizedBox(
            height: 130,
            width: double.infinity,
            child: CustomPaint(
              painter: HistoryPainter(history),
            ),
          ),
          const SizedBox(height: 8),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Older', style: TextStyle(color: muted, fontSize: 10)),
              Text('Latest', style: TextStyle(color: muted, fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }

  Widget runtimeCard() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: cyan.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.timer, color: cyan, size: 27),
          ),
          const SizedBox(width: 13),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pump Running Time', style: TextStyle(color: muted)),
                SizedBox(height: 5),
                Text(
                  'Total session runtime',
                  style: TextStyle(fontSize: 11, color: muted),
                ),
              ],
            ),
          ),
          Text(
            runtimeText,
            style: const TextStyle(
              fontSize: 20,
              color: cyan,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget alertsCard() {
    final List<Map<String, dynamic>> alerts = [];

    if (overflow) {
      alerts.add({
        'title': 'Tank overflow detected',
        'subtitle': 'Pump has been stopped for safety.',
        'icon': Icons.warning,
        'color': Colors.redAccent,
      });
    }

    if (water <= 30) {
      alerts.add({
        'title': 'Low water level',
        'subtitle': 'Water level is below 30%.',
        'icon': Icons.water_drop,
        'color': Colors.orangeAccent,
      });
    }

    if (turbidity >= 60) {
      alerts.add({
        'title': 'High turbidity reading',
        'subtitle': 'Water appears cloudy in this demo.',
        'icon': Icons.opacity,
        'color': Colors.orangeAccent,
      });
    }

    if (alerts.isEmpty) {
      alerts.add({
        'title': 'All systems normal',
        'subtitle': 'No active alerts at the moment.',
        'icon': Icons.check_circle,
        'color': Colors.greenAccent,
      });
    }

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.notifications_active, color: cyan),
              SizedBox(width: 8),
              Text(
                'Smart Alerts',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...alerts.map(
            (alert) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Icon(alert['icon'] as IconData,
                      color: alert['color'] as Color),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          alert['title'] as String,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          alert['subtitle'] as String,
                          style: const TextStyle(
                            color: muted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget footer() {
    return const Column(
      children: [
        Icon(Icons.water_drop, color: cyan, size: 25),
        SizedBox(height: 7),
        Text(
          'AquaSense',
          style: TextStyle(
            color: cyan,
            fontSize: 17,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        SizedBox(height: 5),
        Text(
          'Designed by Sai & TEAM',
          style: TextStyle(color: muted, fontSize: 12),
        ),
        SizedBox(height: 4),
        Text(
          'SMART WATER MONITORING SYSTEM',
          style: TextStyle(
            color: muted,
            fontSize: 9,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }
}

class WaterTankPainter extends CustomPainter {
  final double level;
  final double animation;

  WaterTankPainter({
    required this.level,
    required this.animation,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(12, 8, size.width - 24, size.height - 16);
    final tank = RRect.fromRectAndRadius(
      rect,
      const Radius.circular(35),
    );

    final borderPaint = Paint()
      ..color = cyan.withOpacity(0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawRRect(tank, borderPaint);

    canvas.save();
    canvas.clipRRect(tank);

    final waterHeight = rect.height * (level / 100);
    final waterTop = rect.bottom - waterHeight;

    final waterPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF16DDF4), Color(0xFF0877B7)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(rect);

    final path = Path()..moveTo(rect.left, waterTop);

    for (double x = 0; x <= rect.width; x += 3) {
      final y = waterTop +
          math.sin((x / rect.width * math.pi * 2) + animation * math.pi * 2) *
              5;
      path.lineTo(rect.left + x, y);
    }

    path
      ..lineTo(rect.right, rect.bottom)
      ..lineTo(rect.left, rect.bottom)
      ..close();

    canvas.drawPath(path, waterPaint);
    canvas.restore();

    canvas.drawRRect(tank, borderPaint);
  }

  @override
  bool shouldRepaint(covariant WaterTankPainter oldDelegate) {
    return oldDelegate.level != level ||
        oldDelegate.animation != animation;
  }
}

class HistoryPainter extends CustomPainter {
  final List<double> values;

  HistoryPainter(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.08)
      ..strokeWidth = 1;

    for (int i = 0; i <= 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (values.length < 2) return;

    final points = <Offset>[];

    for (int i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      final y = size.height -
          (values[i].clamp(0, 100) / 100 * size.height);
      points.add(Offset(x, y));
    }

    final path = Path()..moveTo(points.first.dx, points.first.dy);

    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          cyan.withOpacity(0.3),
          cyan.withOpacity(0.01),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Offset.zero & size);

    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = cyan
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, linePaint);

    final dotPaint = Paint()..color = Colors.white;
    canvas.drawCircle(points.last, 4, dotPaint);
  }

  @override
  bool shouldRepaint(covariant HistoryPainter oldDelegate) => true;
}
