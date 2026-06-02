import 'dart:math';
import 'package:flutter/material.dart';

class CyberpunkBackground extends StatefulWidget {
  const CyberpunkBackground({super.key});

  @override
  State<CyberpunkBackground> createState() => _CyberpunkBackgroundState();
}

class _CyberpunkBackgroundState extends State<CyberpunkBackground> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_Particle> _particles =[];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..addListener(() {
      _updateParticles();
    })..repeat();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initParticles(MediaQuery.of(context).size);
    });
  }

  void _initParticles(Size size) {
    _particles.clear();
    int count = (size.width * size.height / 15000).clamp(20, 100).toInt();
    for (int i = 0; i < count; i++) {
      _particles.add(
        _Particle(
          x: _random.nextDouble() * size.width,
          y: _random.nextDouble() * size.height,
          dx: (_random.nextDouble() - 0.5) * 1.5,
          dy: (_random.nextDouble() - 0.5) * 1.5,
          radius: _random.nextDouble() * 2 + 1,
        ),
      );
    }
  }

  void _updateParticles() {
    final size = MediaQuery.of(context).size;
    if (_particles.isEmpty) return;

    setState(() {
      for (var p in _particles) {
        p.x += p.dx;
        p.y += p.dy;

        if (p.x < 0 || p.x > size.width) p.dx *= -1;
        if (p.y < 0 || p.y > size.height) p.dy *= -1;
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: const Color(0xFF070B19),
      child: CustomPaint(
        painter: _NetworkPainter(_particles),
      ),
    );
  }
}

class _Particle {
  double x;
  double y;
  double dx;
  double dy;
  double radius;

  _Particle({
    required this.x,
    required this.y,
    required this.dx,
    required this.dy,
    required this.radius,
  });
}

class _NetworkPainter extends CustomPainter {
  final List<_Particle> particles;

  _NetworkPainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00F0FF)
      ..style = PaintingStyle.fill;

    final linePaint = Paint()
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    for (var p in particles) {
      canvas.drawCircle(Offset(p.x, p.y), p.radius, paint);
    }

    const double connectionDistance = 150.0;

    for (int i = 0; i < particles.length; i++) {
      for (int j = i + 1; j < particles.length; j++) {
        final p1 = particles[i];
        final p2 = particles[j];
        final double dist = sqrt(pow(p1.x - p2.x, 2) + pow(p1.y - p2.y, 2));

        if (dist < connectionDistance) {
          final opacity = 1.0 - (dist / connectionDistance);
          linePaint.color = const Color(0xFF00F0FF).withOpacity(opacity * 0.5);
          canvas.drawLine(Offset(p1.x, p1.y), Offset(p2.x, p2.y), linePaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}