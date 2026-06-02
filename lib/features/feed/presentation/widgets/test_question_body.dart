import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../domain/entities/test_entity.dart';
import '../../../ai_mentor/presentation/widgets/glowing_ai_button.dart';
import '../../../ai_mentor/presentation/widgets/mentor_markdown.dart';
import 'explanation_card.dart';
import 'option_button.dart';

class TestQuestionBody extends StatelessWidget {
  final TestEntity question;
  final int? selectedOptionIndex;
  final bool showResult;
  final bool isAnswerCorrect;
  final bool optionsCollapsed;
  final Function(int) onOptionTap;
  final VoidCallback onShowAllOptions;
  final VoidCallback onShowAi;
  final bool showAiHelper;
  final VoidCallback onNextPressed;
  final bool isLastQuestion;

  const TestQuestionBody({
    super.key,
    required this.question,
    required this.selectedOptionIndex,
    required this.showResult,
    required this.isAnswerCorrect,
    required this.optionsCollapsed,
    required this.onOptionTap,
    required this.onShowAllOptions,
    required this.onShowAi,
    required this.showAiHelper,
    required this.onNextPressed,
    required this.isLastQuestion,
  });

  void _showZoomDialog(BuildContext context, String text) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: const Color(0xFF38BDF8).withOpacity(0.5), width: 1.5),
        ),
        titlePadding: const EdgeInsets.only(top: 20, right: 20),
        title: Align(
          alignment: Alignment.centerRight,
          child: IconButton(
            icon: const Icon(Icons.close_rounded, color: Color(0xFF94A3B8)),
            onPressed: () {
              if (Navigator.canPop(dialogContext)) {
                Navigator.pop(dialogContext);
              }
            },
          ),
        ),
        content: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: MentorMarkdown(
            text: text,
            selectable: true,
            textStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: 22,
              height: 1.6,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isLongText = question.question.length > 100;

    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingLarge),
      child: Column(
        children:[
          const SizedBox(height: AppSizes.paddingLarge),

          Container(
            width: double.infinity,
            padding: EdgeInsets.all(isLongText ? 16 : 8),
            child: MentorMarkdown(
              text: question.question,
              selectable: false,
              textStyle: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontSize: isLongText ? 18 : 22,
                height: 1.4,
                color: Colors.white,
              ),
            ),
          ),

          if (isLongText)
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF38BDF8).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.zoom_in, color: Color(0xFF38BDF8)),
                  onPressed: () => _showZoomDialog(context, question.question),
                ),
              ),
            ),

          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: Column(
              children:[
                ...List.generate(
                  question.options.length,
                      (optIndex) {
                    final isSelected = selectedOptionIndex == optIndex;
                    final isCorrect = optIndex == question.correctIndex;
                    final shouldShow = !optionsCollapsed || isSelected || isCorrect;

                    return Visibility(
                      visible: shouldShow,
                      child: OptionButton(
                        text: question.options[optIndex],
                        isSelected: isSelected,
                        isCorrect: isCorrect,
                        showResult: showResult,
                        onTap: () => onOptionTap(optIndex),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          if (showResult && optionsCollapsed)
            TextButton(
              onPressed: onShowAllOptions,
              child: const Text("Barcha variantlarni ko'rish", style: TextStyle(color: Color(0xFF94A3B8))),
            ),

          if (showResult)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children:[
                  if (!isAnswerCorrect && showAiHelper)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: GlowingAiButton(onPressed: onShowAi)
                          .animate()
                          .fadeIn(delay: 100.ms)
                          .slideY(begin: 0.5, end: 0),
                    ),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: onNextPressed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isLastQuestion ? const Color(0xFFF59E0B) : const Color(0xFF38BDF8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children:[
                          Text(
                            isLastQuestion ? "Natijani ko'rish 🏆" : "Keyingi savol ➡️",
                            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ).animate().scale(delay: 200.ms, curve: Curves.easeOutBack),
                  ),
                ],
              ),
            ),

          if (showResult && question.explanation != null)
            ExplanationCard(text: question.explanation!),
          const SizedBox(height: 100),
        ],
      ),
    );
  }
}