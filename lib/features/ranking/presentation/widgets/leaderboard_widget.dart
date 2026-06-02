import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/providers/animation_provider.dart';
import '../../../../core/providers/idle_provider.dart';
import '../providers/leaderboard_provider.dart';

class LeaderboardWidget extends ConsumerStatefulWidget {
  final String testSetId;
  const LeaderboardWidget({super.key, required this.testSetId});

  @override
  ConsumerState<LeaderboardWidget> createState() => _LeaderboardWidgetState();
}

class _LeaderboardWidgetState extends ConsumerState<LeaderboardWidget> {
  bool _isExpanded = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 8), () {
      if (mounted && _isExpanded) {
        setState(() => _isExpanded = false);
      }
    });
  }

  void _toggleState() {
    setState(() => _isExpanded = !_isExpanded);
    if (_isExpanded) {
      _startTimer();
    } else {
      _timer?.cancel();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final leaderboardAsync = ref.watch(leaderboardProvider(widget.testSetId));
    final isAnimEnabled = ref.watch(animationProvider);
    final isIdle = ref.watch(idleProvider);

    return leaderboardAsync.when(
      data: (entries) {
        if (entries.isEmpty) return const SizedBox.shrink();

        final width = _isExpanded ? 200.0 : 45.0;
        final height = _isExpanded ? 240.0 : 45.0;
        final borderRadius = _isExpanded ? 16.0 : 25.0;

        return GestureDetector(
          onTap: _toggleState,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            width: width,
            height: height,
            decoration: BoxDecoration(
                color: const Color(0xFF1E293B).withOpacity(0.95),
                borderRadius: BorderRadius.circular(borderRadius),
                border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.6), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF38BDF8).withOpacity(0.2),
                    blurRadius: 15,
                    spreadRadius: 2,
                  )
                ]
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(borderRadius - 1.5),
              child: _isExpanded
                  ? _buildExpandedView(entries, isAnimEnabled && !isIdle)
                  : _buildCollapsedView(entries.length),
            ),
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (e, s) => const SizedBox.shrink(),
    );
  }

  Widget _buildCollapsedView(int count) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.emoji_events_rounded, color: Color(0xFFF59E0B), size: 20),
        Text(count.toString(), style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildExpandedView(List<dynamic> entries, bool shouldAnimate) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Color(0xFF334155))),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Top O'quvchilar", style: TextStyle(color: Color(0xFF38BDF8), fontWeight: FontWeight.bold, fontSize: 13)),
              Icon(Icons.close_rounded, color: Color(0xFF94A3B8), size: 18),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: entries.length,
            physics: const BouncingScrollPhysics(),
            itemBuilder: (context, index) {
              final entry = entries[index];
              final isTop1 = index == 0;
              final color = isTop1 ? const Color(0xFFF59E0B) : const Color(0xFF94A3B8);

              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Row(
                  children: [
                    Text("#${index + 1}", style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(width: 8),
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: color.withOpacity(0.2),
                      child: Text(entry.userName.substring(0, 1).toUpperCase(), style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        entry.userName,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text("${entry.score}", style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold, fontSize: 13)),
                  ],
                ),
              ).animate().fadeIn(delay: Duration(milliseconds: index * 50)).slideX(begin: 0.1);
            },
          ),
        )
      ],
    );
  }
}