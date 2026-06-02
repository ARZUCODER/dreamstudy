import 'dart:math';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DashboardStats {
  final int totalUsers;
  final int guestUsers;
  final int premiumUsers;
  final int activeDuels;
  final int totalTests;

  DashboardStats({
    required this.totalUsers,
    required this.guestUsers,
    required this.premiumUsers,
    required this.activeDuels,
    required this.totalTests,
  });
}

final adminDashboardProvider = FutureProvider.autoDispose<DashboardStats>((ref) async {
  final firestore = FirebaseFirestore.instance;

  final usersCountQuery = await firestore.collection('users').count().get();
  final totalUsers = usersCountQuery.count ?? 0;

  final guestsCountQuery = await firestore.collection('guests').count().get();
  final guestUsers = guestsCountQuery.count ?? 0;

  final premiumQuery = await firestore
      .collection('users')
      .where('premiumExpiresAt', isGreaterThan: Timestamp.now())
      .count()
      .get();
  final premiumUsers = premiumQuery.count ?? 0;

  final duelsQuery = await firestore
      .collection('groups')
      .where('status', isEqualTo: 'inProgress')
      .count()
      .get();
  final activeDuels = duelsQuery.count ?? 0;

  final testsQuery = await firestore.collection('tests').count().get();
  final totalTests = testsQuery.count ?? 0;

  return DashboardStats(
    totalUsers: totalUsers,
    guestUsers: guestUsers,
    premiumUsers: premiumUsers,
    activeDuels: activeDuels,
    totalTests: totalTests,
  );
});

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(adminDashboardProvider);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children:[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children:[
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children:[
                    Text(
                      "TIZIM HOLATI",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Real vaqtdagi tahlillar va statistika",
                      style: TextStyle(color: Color(0xFF00F0FF), fontSize: 16),
                    ),
                  ],
                ),
                Tooltip(
                  message: "Yangilash",
                  child: IconButton(
                    onPressed: () => ref.invalidate(adminDashboardProvider),
                    icon: const Icon(Icons.refresh_rounded, color: Color(0xFF00F0FF), size: 32),
                  ),
                )
              ],
            ),
            const SizedBox(height: 40),
            statsAsync.when(
              data: (stats) => Row(
                children:[
                  Expanded(
                    child: _StatCard(
                      title: "RO'YXATDAN\nO'TGANLAR",
                      value: stats.totalUsers.toString(),
                      icon: Icons.how_to_reg_rounded,
                      color: const Color(0xFF00F0FF),
                      delay: 0,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      title: "MEHMON\nFOYDALANUVCHILAR",
                      value: stats.guestUsers.toString(),
                      icon: Icons.person_outline_rounded,
                      color: const Color(0xFFFCEE0A),
                      delay: 100,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      title: "PRO\nFOYDALANUVCHILAR",
                      value: stats.premiumUsers.toString(),
                      icon: Icons.workspace_premium,
                      color: const Color(0xFFFF9900),
                      delay: 200,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      title: "FAOL\nDUELLAR",
                      value: stats.activeDuels.toString(),
                      icon: Icons.local_fire_department_rounded,
                      color: const Color(0xFFFF003C),
                      delay: 300,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      title: "YARATILGAN\nTESTLAR",
                      value: stats.totalTests.toString(),
                      icon: Icons.memory,
                      color: const Color(0xFF39FF14),
                      delay: 400,
                    ),
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF00F0FF))),
              error: (e, s) => Center(child: Text("Xatolik: $e", style: const TextStyle(color: Color(0xFFFF003C)))),
            ),
            const SizedBox(height: 40),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  width: double.infinity,
                  height: 400,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111827).withOpacity(0.6),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children:[
                      const Text(
                        "TIZIM FAOLLIGI GRAFIGI (JONLI)",
                        style: TextStyle(
                          color: Color(0xFF00F0FF),
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Expanded(
                        child: _CyberpunkChart(),
                      ),
                    ],
                  ),
                ),
              ),
            ).animate().fadeIn(duration: const Duration(seconds: 1)),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final int delay;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111827).withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.5), width: 1.5),
        boxShadow:[
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children:[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children:[
              Icon(icon, color: color, size: 28),
              Icon(Icons.show_chart, color: color.withOpacity(0.5), size: 20),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
                shadows:[Shadow(color: color, blurRadius: 10)],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.0,
              height: 1.4,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delay)).slideY(begin: 0.2);
  }
}

class _CyberpunkChart extends StatefulWidget {
  const _CyberpunkChart();

  @override
  State<_CyberpunkChart> createState() => _CyberpunkChartState();
}

class _CyberpunkChartState extends State<_CyberpunkChart> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<double> _dataPoints =[];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < 20; i++) {
      _dataPoints.add(_random.nextDouble() * 100);
    }
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 2))..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _ChartPainter(_dataPoints, _controller.value),
          size: Size.infinite,
        );
      },
    );
  }
}

class _ChartPainter extends CustomPainter {
  final List<double> dataPoints;
  final double animationValue;

  _ChartPainter(this.dataPoints, this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    if (dataPoints.isEmpty) return;

    final paint = Paint()
      ..color = const Color(0xFF00F0FF)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final shadowPaint = Paint()
      ..color = const Color(0xFF00F0FF).withOpacity(0.5)
      ..strokeWidth = 6
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8)
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..style = PaintingStyle.fill;

    final path = Path();
    final fillPath = Path();

    final stepX = size.width / (dataPoints.length - 1);
    final maxY = dataPoints.reduce(max);
    final minY = dataPoints.reduce(min);
    final rangeY = maxY - minY == 0 ? 1 : maxY - minY;

    double getX(int index) => index * stepX;
    double getY(int index) => size.height - ((dataPoints[index] - minY) / rangeY) * size.height * 0.8 - (size.height * 0.1);

    path.moveTo(getX(0), getY(0));
    fillPath.moveTo(getX(0), size.height);
    fillPath.lineTo(getX(0), getY(0));

    final drawCount = (dataPoints.length * animationValue).ceil();

    for (int i = 1; i < drawCount; i++) {
      final cx = (getX(i - 1) + getX(i)) / 2;
      path.quadraticBezierTo(cx, getY(i - 1), getX(i), getY(i));
      fillPath.quadraticBezierTo(cx, getY(i - 1), getX(i), getY(i));
    }

    if (drawCount > 0) {
      fillPath.lineTo(getX(drawCount - 1), size.height);
      fillPath.close();

      fillPaint.shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors:[
          const Color(0xFF00F0FF).withOpacity(0.4 * animationValue),
          const Color(0xFF00F0FF).withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTRB(0, 0, size.width, size.height));

      canvas.drawPath(fillPath, fillPaint);
      canvas.drawPath(path, shadowPaint);
      canvas.drawPath(path, paint);

      final pointPaint = Paint()
        ..color = const Color(0xFF39FF14)
        ..style = PaintingStyle.fill;

      final pointShadow = Paint()
        ..color = const Color(0xFF39FF14).withOpacity(0.8)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5)
        ..style = PaintingStyle.fill;

      for (int i = 0; i < drawCount; i++) {
        canvas.drawCircle(Offset(getX(i), getY(i)), 4, pointShadow);
        canvas.drawCircle(Offset(getX(i), getY(i)), 4, pointPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}