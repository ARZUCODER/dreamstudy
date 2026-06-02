import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../providers/ai_provider.dart';
import 'mentor_markdown.dart';
import 'typing_text_effect.dart';

class AiExplanationSheet extends ConsumerStatefulWidget {
  final String question;
  final String userAnswer;
  final String correctAnswer;

  const AiExplanationSheet({
    super.key,
    required this.question,
    required this.userAnswer,
    required this.correctAnswer,
  });

  @override
  ConsumerState<AiExplanationSheet> createState() => _AiExplanationSheetState();
}

class _AiExplanationSheetState extends ConsumerState<AiExplanationSheet> {
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  void _sendMessage() {
    final text = _chatController.text.trim();
    if (text.isEmpty) return;

    FocusScope.of(context).unfocus();
    _chatController.clear();

    final params = AiParams(question: widget.question, userAnswer: widget.userAnswer, correctAnswer: widget.correctAnswer);
    ref.read(aiChatProvider(params).notifier).askFollowUpQuestion(text);

    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 100,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _chatController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final params = AiParams(question: widget.question, userAnswer: widget.userAnswer, correctAnswer: widget.correctAnswer);
    final chatState = ref.watch(aiChatProvider(params));
    final screenHeight = MediaQuery.of(context).size.height;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: screenHeight * 0.85),
        decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.5), width: 2),
            boxShadow:[
              BoxShadow(color: const Color(0xFF38BDF8).withOpacity(0.2), blurRadius: 40, spreadRadius: 5)
            ]
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children:[
            const SizedBox(height: 12),
            Center(
              child: Container(
                width: 50,
                height: 6,
                decoration: BoxDecoration(
                  color: const Color(0xFF334155),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children:[
                  Row(
                    children:[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF38BDF8).withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.psychology_rounded, color: Color(0xFF38BDF8), size: 28),
                      ),
                      const SizedBox(width: 16),
                      Text("AI Mentor", style: AppTextStyles.h2.copyWith(color: Colors.white, fontSize: 20)),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: Color(0xFF94A3B8), size: 28),
                  ),
                ],
              ),
            ),
            const Divider(color: Color(0xFF1E293B), thickness: 2, height: 0),

            Expanded(
              child: chatState.when(
                data: (messages) {
                  return ListView.builder(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(24),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final msg = messages[index];

                      if (msg.text == "loading...") {
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(24).copyWith(topLeft: const Radius.circular(4)),
                              border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.3)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children:[
                                const SizedBox(
                                  width: 20, height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2.5, color: Color(0xFF38BDF8)),
                                ),
                                const SizedBox(width: 16),
                                Text("AI Mentor o'ylamoqda...", style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF38BDF8))),
                              ],
                            ),
                          ),
                        ).animate().fadeIn();
                      }

                      return Align(
                        alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 20),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
                          decoration: BoxDecoration(
                            gradient: msg.isUser
                                ? const LinearGradient(colors:[Color(0xFF38BDF8), Color(0xFF818CF8)])
                                : null,
                            color: msg.isUser ? null : const Color(0xFF1E293B),
                            border: msg.isUser ? null : Border.all(color: const Color(0xFF334155)),
                            borderRadius: BorderRadius.circular(24).copyWith(
                              topLeft: msg.isUser ? const Radius.circular(24) : const Radius.circular(4),
                              topRight: msg.isUser ? const Radius.circular(4) : const Radius.circular(24),
                            ),
                            boxShadow: msg.isUser ?[BoxShadow(color: const Color(0xFF38BDF8).withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))] : null,
                          ),
                          child: msg.isTyping
                              ? TypingTextEffect(text: msg.text)
                              : MentorMarkdown(
                            text: msg.text,
                            selectable: true,
                            textStyle: AppTextStyles.bodyMedium.copyWith(color: Colors.white, height: 1.6, fontSize: 15),
                          ),
                        ),
                      ).animate().fadeIn().slideY(begin: 0.1);
                    },
                  );
                },
                loading: () => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children:[
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFF38BDF8).withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const CircularProgressIndicator(color: Color(0xFF38BDF8), strokeWidth: 3),
                      ),
                      const SizedBox(height: 24),
                      Text("Siz uchun javobni tahlil qilmoqdaman...", style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF94A3B8)))
                          .animate(onPlay: (c) => c.repeat()).shimmer(duration: const Duration(milliseconds: 1500)),
                    ],
                  ),
                ),
                error: (err, stack) => Center(child: Text("Xatolik: $err", style: const TextStyle(color: Color(0xFFF43F5E)))),
              ),
            ),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: const BoxDecoration(
                color: Color(0xFF1E293B),
                border: Border(top: BorderSide(color: Color(0xFF334155), width: 2)),
              ),
              child: Row(
                children:[
                  Expanded(
                    child: TextField(
                      controller: _chatController,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                      decoration: InputDecoration(
                        hintText: "Yana savolim bor...",
                        hintStyle: const TextStyle(color: Color(0xFF64748B)),
                        filled: true,
                        fillColor: const Color(0xFF0F172A),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 55,
                    height: 55,
                    decoration: BoxDecoration(
                        gradient: const LinearGradient(colors:[Color(0xFF38BDF8), Color(0xFF818CF8)]),
                        shape: BoxShape.circle,
                        boxShadow:[
                          BoxShadow(color: const Color(0xFF38BDF8).withOpacity(0.4), blurRadius: 15, offset: const Offset(0, 4))
                        ]
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded, color: Colors.white, size: 24),
                      onPressed: _sendMessage,
                    ),
                  ).animate().scale(delay: const Duration(milliseconds: 200)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}