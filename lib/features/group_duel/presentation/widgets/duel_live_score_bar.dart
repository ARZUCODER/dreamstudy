import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../providers/group_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

class DuelLiveScoreBar extends ConsumerWidget {
  final String groupId;
  const DuelLiveScoreBar({super.key, required this.groupId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membersAsync = ref.watch(groupMembersStreamProvider(groupId));
    final currentUser = ref.watch(authStateChangesProvider).value;

    return membersAsync.when(
      data: (members) {
        final sortedMembers = List.of(members)..sort((a, b) => b.score.compareTo(a.score));

        return Container(
          height: 100,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: const BoxDecoration(
            color: Color(0xFF0F172A),
            border: Border(
              bottom: BorderSide(color: Color(0xFF1E293B), width: 2),
            ),
          ),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: sortedMembers.length,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemBuilder: (context, index) {
              final member = sortedMembers[index];
              final isMe = member.uid == currentUser?.uid;

              return Container(
                width: 65,
                margin: const EdgeInsets.only(right: 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children:[
                    Stack(
                      alignment: Alignment.bottomRight,
                      children:[
                        Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: isMe ? const Color(0xFF38BDF8) : Colors.transparent, width: 2),
                          ),
                          child: CircleAvatar(
                            radius: 22,
                            backgroundColor: isMe ? const Color(0xFF38BDF8) : const Color(0xFF1E293B),
                            child: Text(
                              member.name.substring(0, 1).toUpperCase(),
                              style: AppTextStyles.bodyLarge.copyWith(
                                color: isMe ? Colors.white : const Color(0xFF94A3B8),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        if (member.isFinished)
                          Container(
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                            ),
                            child: const Icon(Icons.check_circle, color: Color(0xFF10B981), size: 16),
                          ).animate().scale(duration: const Duration(milliseconds: 300), curve: Curves.easeOutBack),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Flexible(
                      child: Text(
                        member.name,
                        style: AppTextStyles.bodySmall.copyWith(
                          fontWeight: isMe ? FontWeight.bold : FontWeight.normal,
                          color: isMe ? const Color(0xFF38BDF8) : const Color(0xFF94A3B8),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Text(
                      "${member.score} ball",
                      style: AppTextStyles.bodySmall.copyWith(
                        color: const Color(0xFF10B981),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: const Duration(milliseconds: 400));
            },
          ),
        );
      },
      loading: () => const SizedBox(
        height: 100,
        child: Center(child: CircularProgressIndicator(color: Color(0xFF38BDF8), strokeWidth: 2)),
      ),
      error: (e, s) => SizedBox(
        height: 100,
        child: Center(child: Text("Tarmoq xatosi", style: TextStyle(color: Colors.red, fontSize: 12))),
      ),
    );
  }
}