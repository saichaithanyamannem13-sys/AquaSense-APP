
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() {
  runApp(const AquaSenseApp());
}

const Color navy = Color(0xFF071426);
const Color panel = Color(0xFF10243B);
const Color cyan = Color(0xFF18D8E8);
const Color muted = Color(0xFF91A9C0);

class AquaSenseApp extends StatelessWidget {
  const AquaSenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AquaSense',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: navy,
        colorScheme: ColorScheme.fromSeed(
          seedColor: cyan,
          brightness: Brightness.dark,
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
  final List<double> history = [65, 68, 66, 70, 69, 72];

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
          water += random.nextDouble() * 8 - 4;
          water = water.clamp(5, 100).toDouble();
          turbidity = (turbidity + random.nextDouble() * 10 - 5)
              .clamp(5, 100).toDouble();
          raining = random.nextInt(5) == 0;
        }

        updatePump();

        if (pumpOn) {
          runtime += 3;
          water = (water - 1.2).clamp(0, 100).toDouble();
        } else if (demoMode) {
          usage += 0.2;
        }

        if (history.length >= 12) {
          history.removeAt(0);
        }
        history.add(water);
      });
    });
  }

  void updatePump() {
    if (overflow) {
      pumpOn = false;
      return;
    }

    if (autoPump) {
      if (water <= 30) pumpOn = true;
      if (water >= 85) pumpOn = false;
    }
  }

  void setWater(double value) {
    setState(() {
      water = value;
      updatePump();
    });
  }

  void setPump(bool value) {
    setState(() {
      if (!autoPump && !overflow) {
        pumpOn = value;
      }
    });
  }

  String get pumpRuntime {
    final h = runtime ~/ 3600;
    final m = (runtime % 3600) ~/ 60;
    final s = runtime % 60;
    return '${h.toString().padLeft(2, '0')}:'
        '${m.toString().padLeft(2, '0')}:'
        '${s.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    timer?.cancel();
    waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
          children: [
            header(),
            const SizedBox(height: 22),
            modeCard(),
            const SizedBox(height: 18),
            waterCard(),
            const SizedBox(height: 18),
            overviewCard(),
            const SizedBox(height: 18),
            pumpCard(),
            const SizedBox(height: 18),
            manualCard(),
            const SizedBox(height: 18),
            historyCard(),
            const SizedBox(height: 18),
            alertsCard(),
            const SizedBox(height: 24),
            const Center(
              child: Column(
                children: [
                  Text(
                    'AquaSense',
                    style: TextStyle(
                      color: cyan,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Designed by Sai & TEAM',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Smart Water Monitoring System',
                    style: TextStyle(color: muted, fontSize: 10),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget header() {
    return Row(
      children: [
        Container(
          width: 54,
          height: 54,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: panel,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cyan.withOpacity(0.35)),
          ),
          child: Image.asset(
            'assets/aquasense_logo.png',
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.water_drop_rounded,
              color: cyan,
              size: 34,
            ),
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AquaSense',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                'Intelligent Water Management',
                style: TextStyle(color: muted, fontSize: 11),
              ),
            ],
          ),
        ),
        const Icon(Icons.wifi_rounded, color: cyan),
      ],
    );
  }

  Widget modeCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF12344D), Color(0xFF10243B)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cyan.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.tune_rounded, color: cyan, size: 25),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Operating Mode',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Text(
                  demoMode ? 'Automatic Demo' : 'Manual Control',
                  style: const TextStyle(color: muted, fontSize: 12),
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
                updatePump();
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
        border: Border.all(color: cyan.withOpacity(0.18)),
      ),
      child: Column(
        children: [
          const Row(
            children: [
              Icon(Icons.water_drop_rounded, color: cyan),
              SizedBox(width: 8),
              Text('Tank Water Level',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Spacer(),
              Icon(Icons.auto_awesome, color: cyan, size: 17),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 190,
            width: 190,
            child: AnimatedBuilder(
              animation: waveController,
              builder: (context, child) {
                return CustomPaint(
                  painter: WaterTankPainter(
                    level: water / 100,
                    animation: waveController.value,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${water.toStringAsFixed(0)}%',
                          style: const TextStyle(
                            fontSize: 37,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text('WATER LEVEL',
                            style: TextStyle(
                              color: muted,
                              fontSize: 10,
                              letterSpacing: 1.5,
                            )),
                      ],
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
              const Text('0%', style: TextStyle(color: muted)),
              Text(
                water >= 85 ? 'Tank Almost Full' :
                water <= 30 ? 'Low Water Level' : 'Normal Level',
                style: const TextStyle(
                  color: cyan,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Text('100%', style: TextStyle(color: muted)),
            ],
          ),
        ],
      ),
    );
  }

  Widget overviewCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('System Overview',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: infoTile(
              Icons.opacity_rounded,
              'Turbidity',
              '${turbidity.toStringAsFixed(0)}%',
              turbidity >= 60 ? Colors.orange : cyan,
            )),
            const SizedBox(width: 10),
            Expanded(child: infoTile(
              Icons.cloud_rounded,
              'Rain Status',
              raining ? 'Detected' : 'No Rain',
              raining ? cyan : muted,
            )),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: infoTile(
              Icons.water_damage_rounded,
              'Overflow',
              overflow ? 'Detected' : 'Normal',
              overflow ? Colors.redAccent : cyan,
            )),
            const SizedBox(width: 10),
            Expanded(child: infoTile(
              Icons.water_rounded,
              'Usage',
              '${usage.toStringAsFixed(1)} L',
              cyan,
            )),
          ],
        ),
      ],
    );
  }

  Widget infoTile(IconData icon, String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(color: muted, fontSize: 11)),
          const SizedBox(height: 4),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            child: Text(
              value,
              key: ValueKey(value),
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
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
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: pumpOn ? cyan.withOpacity(0.65) : Colors.white10,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: pumpOn
                      ? cyan.withOpacity(0.2)
                      : Colors.white.withOpacity(0.06),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.water_pump_rounded,
                  color: pumpOn ? cyan : muted,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Water Pump',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Text(
                        pumpOn ? 'PUMP RUNNING' : 'PUMP STOPPED',
                        key: ValueKey(pumpOn),
                        style: TextStyle(
                          color: pumpOn ? cyan : muted,
                          fontSize: 11,
                        ),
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
          const Divider(color: Colors.white12, height: 25),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(autoPump ? 'AUTO CONTROL' : 'MANUAL CONTROL',
                  style: const TextStyle(color: muted, fontSize: 11)),
              Text('Runtime  $pumpRuntime',
                  style: const TextStyle(color: cyan, fontSize: 12)),
            ],
          ),
          if (!autoPump) ...[
            const SizedBox(height: 12),
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: overflow ? null : () => setPump(!pumpOn),
                style: FilledButton.styleFrom(
                  backgroundColor: pumpOn ? Colors.redAccent : cyan,
                  foregroundColor: navy,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: Icon(
                  pumpOn ? Icons.stop_rounded : Icons.play_arrow_rounded,
                ),
                label: Text(pumpOn ? 'STOP PUMP' : 'START PUMP'),
              ),
            ),
          ],
          if (overflow)
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text(
                'Overflow detected — pump locked OFF',
                style: TextStyle(color: Colors.redAccent, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  Widget manualCard() {
    return AnimatedOpacity(
      opacity: demoMode ? 0.45 : 1,
      duration: const Duration(milliseconds: 300),
      child: Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: panel,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Manual Sensor Controls',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            const Text('Turn off Automatic Demo to adjust values.',
                style: TextStyle(color: muted, fontSize: 11)),
            const SizedBox(height: 18),
            sliderControl(
              'Water Level',
              water,
              '%',
              (v) => setWater(v),
            ),
            sliderControl(
              'Turbidity',
              turbidity,
              '%',
              (v) => setState(() => turbidity = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeColor: cyan,
              title: const Text('Rain Detected',
                  style: TextStyle(fontSize: 13)),
              value: raining,
              onChanged: demoMode
                  ? null
                  : (v) => setState(() => raining = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeColor: Colors.redAccent,
              title: const Text('Overflow Sensor',
                  style: TextStyle(fontSize: 13)),
              value: overflow,
              onChanged: demoMode
                  ? null
                  : (v) {
                      setState(() {
                        overflow = v;
                        updatePump();
                      });
                    },
            ),
          ],
        ),
      ),
    );
  }

  Widget sliderControl(
    String title,
    double value,
    String unit,
    ValueChanged<double> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontSize: 13)),
            Text('${value.toStringAsFixed(0)}$unit',
                style: const TextStyle(color: cyan)),
          ],
        ),
        Slider(
          value: value.clamp(0, 100),
          min: 0,
          max: 100,
          activeColor: cyan,
          inactiveColor: Colors.white12,
          onChanged: demoMode ? null : onChanged,
        ),
      ],
    );
  }

  Widget historyCard() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Water Level History',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          const Text('Recent readings',
              style: TextStyle(color: muted, fontSize: 11)),
          const SizedBox(height: 20),
          SizedBox(
            height: 115,
            width: double.infinity,
            child: CustomPaint(
              painter: HistoryPainter(List<double>.from(history)),
            ),
          ),
        ],
      ),
    );
  }

  Widget alertsCard() {
    final messages = <String>[];
    if (water <= 30) messages.add('Low water level detected');
    if (water >= 90) messages.add('Tank is almost full');
    if (turbidity >= 60) messages.add('High turbidity reading');
    if (overflow) messages.add('Overflow detected — pump stopped');
    if (messages.isEmpty) messages.add('All systems operating normally');

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.notifications_active_rounded, color: cyan),
              SizedBox(width: 9),
              Text('Smart Alerts',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          ...messages.map((message) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                const Icon(Icons.circle, color: cyan, size: 7),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(message,
                      style: const TextStyle(fontSize: 12, color: muted)),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}

class WaterTankPainter extends CustomPainter {
  final double level;
  final double animation;

  WaterTankPainter({required this.level, required this.animation});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 7;
    final circle = Rect.fromCircle(center: center, radius: radius);

    final border = Paint()
      ..color = cyan.withOpacity(0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawCircle(center, radius, border);

    canvas.save();
    canvas.clipPath(Path()..addOval(circle));

    final waterHeight = size.height * (1 - level);
    final waterPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF0A8EBE), Color(0xFF18D8E8)],
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
      ).createShader(Offset.zero & size);

    final path = Path();
    for (double x = 0; x <= size.width; x++) {
      final wave = math.sin((x / size.width * 2 * math.pi) +
              animation * 2 * math.pi) * 5;
      final y = waterHeight + wave;
      if (x == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, waterPaint);
    canvas.restore();
    canvas.drawCircle(center, radius, border);
  }

  @override
  bool shouldRepaint(covariant WaterTankPainter oldDelegate) => true;
}

class HistoryPainter extends CustomPainter {
  final List<double> values;
  HistoryPainter(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = Colors.white12
      ..strokeWidth = 1;

    for (int i = 0; i < 4; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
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

    final line = Paint()
      ..color = cyan
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, line);

    final dot = Paint()..color = cyan;
    for (final point in points) {
      canvas.drawCircle(point, 3, dot);
    }
  }

  @override
  bool shouldRepaint(covariant HistoryPainter oldDelegate) => true;
}
