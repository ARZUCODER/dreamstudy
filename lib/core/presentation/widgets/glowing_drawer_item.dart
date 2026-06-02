import 'dart:math';
import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_sizes.dart';

class GlowingDrawerItem extends StatefulWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const GlowingDrawerItem({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  State<GlowingDrawerItem> createState() => _GlowingDrawerItemState();
}

class _GlowingDrawerItemState extends State<GlowingDrawerItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.paddingMedium, vertical: 8),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusCircular),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingMedium,
                  vertical: AppSizes.paddingSmall + 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSizes.radiusCircular),
                gradient: LinearGradient(
                  colors:[
                    AppColors.primary.withOpacity(0.1),
                    const Color(0xFF9B27AF).withOpacity(0.4),
                    AppColors.primary.withOpacity(0.1),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                  begin: Alignment(cos(_controller.value * 2 * pi),
                      sin(_controller.value * 2 * pi)),
                  end: Alignment(-cos(_controller.value * 2 * pi),
                      -sin(_controller.value * 2 * pi)),
                ),
                border: Border.all(
                  color: const Color(0xFF9B27AF).withOpacity(0.5),
                  width: 1.5,
                ),
                boxShadow:[
                  BoxShadow(
                    color: const Color(0xFF9B27AF)
                        .withOpacity(0.3 * sin(_controller.value * pi)),
                    blurRadius: 12,
                    spreadRadius: 2,
                  )
                ],
              ),
              child: Row(
                children:[
                  Icon(
                    widget.icon,
                    color: Colors.white,
                  ),
                  const SizedBox(width: AppSizes.paddingLarge),
                  Text(
                    widget.title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.auto_awesome,
                    color: Colors.amber,
                    size: 16,
                  )
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}