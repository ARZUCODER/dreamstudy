import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/group_entity.dart';
import '../providers/group_providers.dart';

class GroupLobbyScreen extends ConsumerWidget {
  final String groupId;
  const GroupLobbyScreen({super.key, required this.groupId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupAsync = ref.watch(groupStreamProvider(groupId));
    final membersAsync = ref.watch(groupMembersStreamProvider(groupId));
    final currentUser = ref.watch(authStateChangesProvider).value;

    ref.listen(groupStreamProvider(groupId), (previous, next) {
      if (next.value?.status == GroupStatus.inProgress) {
        context.pushReplacement('/play-test', extra: {
          'test': next.value!.testSet,
          'groupId': groupId,
        });
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        title: Text("Kutish xonasi", style: AppTextStyles.h2.copyWith(color: Colors.white)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: groupAsync.when(
        data: (group) {
          if (group == null) {
            return const Center(child: Text("Guruh topilmadi yoki yopilgan.", style: TextStyle(color: Colors.white)));
          }
          final bool isHost = group.hostId == currentUser?.uid;

          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children:[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.3)),
                      boxShadow:[
                        BoxShadow(color: const Color(0xFF38BDF8).withOpacity(0.1), blurRadius: 20)
                      ]
                  ),
                  child: Column(
                    children:[
                      const Icon(Icons.rocket_launch_rounded, color: Color(0xFF38BDF8), size: 40).animate(onPlay: (c) => c.repeat(reverse: true)).moveY(begin: -2, end: 2),
                      const SizedBox(height: 12),
                      Text(group.testSet.title, style: AppTextStyles.h2.copyWith(color: Colors.white), textAlign: TextAlign.center),
                      const SizedBox(height: 8),
                      Text("${group.testSet.questions.length} ta savol • Jonli Duel", style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF94A3B8)), textAlign: TextAlign.center),
                    ],
                  ),
                ).animate().fadeIn().slideY(begin: -0.2),

                const SizedBox(height: 24),

                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors:[Color(0xFF38BDF8), Color(0xFF818CF8)]),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow:[BoxShadow(color: const Color(0xFF38BDF8).withOpacity(0.4), blurRadius: 15, offset: const Offset(0, 5))],
                  ),
                  child: Column(
                    children:[
                      Text("Do'stlaringizga shu kodni yuboring:", style: AppTextStyles.bodyMedium.copyWith(color: Colors.white), textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children:[
                          SelectableText(
                            group.joinCode,
                            style: AppTextStyles.h1.copyWith(letterSpacing: 10, color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.copy_rounded, color: Colors.white),
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: group.joinCode));
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Kod nusxalandi!"), backgroundColor: Color(0xFF10B981)));
                              },
                            ),
                          )
                        ],
                      ),
                    ],
                  ),
                ).animate().scale(delay: const Duration(milliseconds: 200)),

                const SizedBox(height: 32),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children:[
                    Text("O'quvchilar", style: AppTextStyles.h2.copyWith(color: Colors.white)),
                    membersAsync.when(
                      data: (m) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(color: const Color(0xFF1E293B), borderRadius: BorderRadius.circular(12)),
                        child: Text("${m.length} kishi", style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF38BDF8))),
                      ),
                      loading: () => const SizedBox.shrink(),
                      error: (_,__) => const SizedBox.shrink(),
                    )
                  ],
                ),

                const SizedBox(height: 16),

                Expanded(
                  child: membersAsync.when(
                    data: (members) => ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: members.length,
                      itemBuilder: (context, index) {
                        final member = members[index];
                        final isMe = member.uid == currentUser?.uid;
                        final isMemberHost = member.uid == group.hostId;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E293B),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: isMe ? const Color(0xFF38BDF8) : Colors.transparent, width: 1.5),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            leading: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: isMemberHost ? const Color(0xFFF59E0B) : Colors.transparent, width: 2),
                              ),
                              child: CircleAvatar(
                                backgroundColor: isMe ? const Color(0xFF38BDF8) : const Color(0xFF334155),
                                child: Text(
                                  member.name.substring(0, 1).toUpperCase(),
                                  style: TextStyle(color: isMe ? Colors.white : const Color(0xFF94A3B8), fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            title: Text(member.name + (isMe ? " (Siz)" : ""), style: AppTextStyles.bodyLarge.copyWith(color: Colors.white)),
                            trailing: isMemberHost
                                ? const Icon(Icons.star_rounded, color: Color(0xFFF59E0B))
                                : const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981)),
                          ),
                        ).animate().fadeIn(delay: Duration(milliseconds: index * 100)).slideX();
                      },
                    ),
                    loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF38BDF8))),
                    error: (e, s) => Center(child: Text("Xatolik: $e", style: const TextStyle(color: Colors.red))),
                  ),
                ),

                if (isHost)
                  Padding(
                    padding: const EdgeInsets.only(top: 16.0),
                    child: SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          ref.read(groupNotifierProvider.notifier).startGame(groupId);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF59E0B),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        icon: const Icon(Icons.rocket_launch_rounded, color: Colors.white),
                        label: const Text("Pusk! (O'yinni Boshlash)", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ).animate().slideY(begin: 1, duration: const Duration(milliseconds: 400), curve: Curves.easeOut),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(top: 16.0),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children:[
                          const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF38BDF8))),
                          const SizedBox(width: 12),
                          Text("Asoschi o'yinni boshlashini kuting...", style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF94A3B8))),
                        ],
                      ),
                    ).animate(onPlay: (c) => c.repeat(reverse: true)).fade(duration: const Duration(milliseconds: 800)),
                  )
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF38BDF8))),
        error: (e, s) => Center(child: Text("Xatolik: $e", style: const TextStyle(color: Colors.red))),
      ),
    );
  }
}