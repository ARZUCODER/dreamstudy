import 'dart:math';
import 'package:flutter/material.dart';

class GlowPainter extends CustomPainter {
  final double animationValue;
  final double strokeWidth;
  final double borderRadius;
  final List<Color> colors;

  GlowPainter({
    required this.animationValue,
    required this.strokeWidth,
    this.borderRadius = 0.0,
    this.colors = const [
      Color(0xFF4285F4),
      Color(0xFF9B27AF),
      Color(0xFFF4C20D),
      Color(0xFFDB4437),
      Color(0xFF0F9D58),
      Color(0xFF4285F4),
    ],
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(borderRadius));

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = SweepGradient(
        colors: colors,
        startAngle: 0.0,
        endAngle: 2 * pi,
        transform: GradientRotation(2 * pi * animationValue),
      ).createShader(rect);

    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0)
      ..shader = SweepGradient(
        colors: colors,
        startAngle: 0.0,
        endAngle: 2 * pi,
        transform: GradientRotation(2 * pi * animationValue),
      ).createShader(rect);

    canvas.drawRRect(rrect, glowPaint);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}