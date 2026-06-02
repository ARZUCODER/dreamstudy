import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class RoadmapPathPainter extends CustomPainter {
  final double currentDx;
  final double nextDx;
  final bool isLast;

  RoadmapPathPainter({
    required this.currentDx,
    required this.nextDx,
    required this.isLast,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (isLast) return;

    // Yo'lak chizig'ining qalinligi va rangi
    final paint = Paint()
      ..color = AppColors.primary.withOpacity(0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    final path = Path();

    // Hozirgi tugun (Node) markazi
    final startX = (size.width / 2) + currentDx;
    final startY = size.height / 2;

    // Keyingi tugun (Node) markazi
    final endX = (size.width / 2) + nextDx;
    final endY = size.height + (size.height / 2);

    path.moveTo(startX, startY);

    // Ikki tugun o'rtasida chiroyli S-simon (Bézier) egrilik chizamiz
    path.cubicTo(
      startX, startY + size.height * 0.6,
      endX, endY - size.height * 0.6,
      endX, endY,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant RoadmapPathPainter oldDelegate) {
    return oldDelegate.currentDx != currentDx || oldDelegate.nextDx != nextDx;
  }
}