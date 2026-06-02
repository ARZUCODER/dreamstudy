// TestCard ni yangilaymiz (History saqlash va AI chaqirish uchun)

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../history/domain/entities/test_result_entity.dart';
import '../../../ai_mentor/presentation/widgets/ai_explanation_sheet.dart';
import '../../domain/entities/test_entity.dart';
import 'option_button.dart';

class TestCard extends ConsumerStatefulWidget {
  final TestEntity test;

  const TestCard({super.key, required this.test});

  @override
  ConsumerState<TestCard> createState() => _TestCardState();
}

class _TestCardState extends ConsumerState<TestCard> {
  int? _selectedIndex;
  bool _showResult = false;

  void _handleOptionTap(int index) {
    if (_showResult) return;

    setState(() {
      _selectedIndex = index;
      _showResult = true;
    });

    final isCorrect = index == widget.test.correctIndex;

    // Natijani Isar bazaga saqlash
    final result = TestResultEntity(
      testId: widget.test.id,
      categoryId: widget.test.categoryId,
      userSelectedOptionIndex: index,
      isCorrect: isCorrect,
    );
    ref.read(historyRepositoryProvider).saveTestResult(result);

    // Agar xato bo'lsa, avtomatik AI taklifini ko'rsatish mumkin
    // yoki foydalanuvchi o'zi bosadigan tugma chiqarish mumkin
  }

  void _showAiExplanation() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AiExplanationSheet(
        question: widget.test.question,
        userAnswer: widget.test.options[_selectedIndex!],
        correctAnswer: widget.test.options[widget.test.correctIndex],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.paddingLarge),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Kategoriya chipi
          Align(
            alignment: Alignment.center,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                widget.test.categoryId.toUpperCase(),
                style: AppTextStyles.bodySmall,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            widget.test.question,
            style: AppTextStyles.h2,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          ...List.generate(
            widget.test.options.length,
                (index) => OptionButton(
              text: widget.test.options[index],
              isSelected: _selectedIndex == index,
              isCorrect: index == widget.test.correctIndex,
              showResult: _showResult,
              onTap: () => _handleOptionTap(index),
            ),
          ),
          // AI Tugmasi (Faqat javob berilgandan keyin va xato bo'lsa chiqadi)
          if (_showResult && _selectedIndex != widget.test.correctIndex)
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: ElevatedButton.icon(
                onPressed: _showAiExplanation,
                icon: const Icon(Icons.smart_toy_outlined),
                label: const Text("AI Mentor: Nega xato qildim?"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: AppColors.textPrimary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}