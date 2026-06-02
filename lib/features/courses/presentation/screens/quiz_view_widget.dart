import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../data/models/course_models.dart';
import '../../../ai_mentor/presentation/widgets/mentor_markdown.dart';

class QuizViewWidget extends StatefulWidget {
  final List<CourseQuestion> questions;
  final ValueChanged<int> onComplete;

  const QuizViewWidget({super.key, required this.questions, required this.onComplete});

  @override
  State<QuizViewWidget> createState() => _QuizViewWidgetState();
}

class _QuizViewWidgetState extends State<QuizViewWidget> {
  int _currentIndex = 0;
  int? _selectedOption;
  bool _isAnswered = false;
  int _score = 0;
  bool _showResults = false;
  Timer? _autoAdvanceTimer;

  @override
  void dispose() {
    _autoAdvanceTimer?.cancel();
    super.dispose();
  }

  void _handleSelect(int index) {
    if (_isAnswered) return;

    setState(() {
      _selectedOption = index;
      _isAnswered = true;
      if (_selectedOption == widget.questions[_currentIndex].correctAnswerIndex) {
        _score++;
        _startAutoAdvance(5);
      } else {
        _startAutoAdvance(10);
      }
    });
  }

  void _startAutoAdvance(int seconds) {
    _autoAdvanceTimer?.cancel();
    _autoAdvanceTimer = Timer(Duration(seconds: seconds), () {
      if (mounted) {
        _handleNext();
      }
    });
  }

  void _handleNext() {
    _autoAdvanceTimer?.cancel();
    if (_currentIndex < widget.questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
        _isAnswered = false;
      });
    } else {
      setState(() => _showResults = true);
      _finishQuiz();
    }
  }

  void _finishQuiz() {
    final percentage = ((_score / widget.questions.length) * 100).round();
    widget.onComplete(percentage);
  }

  @override
  Widget build(BuildContext context) {
    if (_showResults) {
      final percentage = ((_score / widget.questions.length) * 100).round();
      final isSuccess = percentage >= 60;
      final resultColor = isSuccess ? const Color(0xFF10B981) : const Color(0xFFF43F5E);

      return Padding(
        padding: const EdgeInsets.all(24.0),
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: resultColor.withOpacity(0.5), width: 2),
            boxShadow:[BoxShadow(color: resultColor.withOpacity(0.2), blurRadius: 30, spreadRadius: 5)],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children:[
              Icon(isSuccess ? Icons.check_circle_rounded : Icons.cancel_rounded, color: resultColor, size: 80).animate().scale(duration: const Duration(milliseconds: 500), curve: Curves.easeOutBack),
              const SizedBox(height: 24),
              Text(isSuccess ? "Ajoyib Natija!" : "Yana urinib ko'ring", style: AppTextStyles.h1.copyWith(color: Colors.white, fontSize: 24), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              Text("Siz ${widget.questions.length} ta savoldan $_score tasiga to'g'ri javob berdingiz.", textAlign: TextAlign.center, style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF94A3B8), fontSize: 16, height: 1.5)),
              const SizedBox(height: 24),
              Text("$percentage%", style: AppTextStyles.h1.copyWith(color: resultColor, fontSize: 48)),
              const SizedBox(height: 40),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children:[
                  if (!isSuccess)
                    SizedBox(
                      height: 55,
                      child: OutlinedButton.icon(
                        onPressed: () => setState(() { _currentIndex = 0; _selectedOption = null; _isAnswered = false; _score = 0; _showResults = false; }),
                        style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFF334155)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                        icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                        label: const Text("Qaytadan", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  if (!isSuccess) const SizedBox(height: 16),
                  SizedBox(
                    height: 55,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF38BDF8), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                      child: const Text("Darsni Yakunlash", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ),
                ],
              )
            ],
          ),
        ).animate().fadeIn(duration: const Duration(milliseconds: 500)).slideY(begin: 0.1),
      );
    }

    final currentQuestion = widget.questions[_currentIndex];

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children:[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children:[
              Text("Savol ${_currentIndex + 1} / ${widget.questions.length}", style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF94A3B8), fontWeight: FontWeight.bold)),
              Text("${((_currentIndex / widget.questions.length) * 100).round()}%", style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF38BDF8), fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(value: _currentIndex / widget.questions.length, minHeight: 8, backgroundColor: const Color(0xFF1E293B), valueColor: const AlwaysStoppedAnimation(Color(0xFF38BDF8))),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: const Color(0xFF1E293B), borderRadius: BorderRadius.circular(24), border: Border.all(color: const Color(0xFF334155))),
            child: MentorMarkdown(
              text: currentQuestion.text,
              selectable: false,
              textStyle: AppTextStyles.h2.copyWith(color: Colors.white, fontSize: 20, height: 1.5),
            ),
          ).animate(key: ValueKey(_currentIndex)).fadeIn(duration: 400.ms).slideY(begin: 0.1),
          const SizedBox(height: 32),
          ...List.generate(currentQuestion.options.length, (index) {
            final isSelected = _selectedOption == index;
            final isCorrect = index == currentQuestion.correctAnswerIndex;

            Color bgColor = const Color(0xFF1E293B);
            Color borderColor = const Color(0xFF334155);
            Color textColor = Colors.white;
            IconData? icon;

            if (_isAnswered) {
              if (isCorrect) {
                bgColor = const Color(0xFF10B981).withOpacity(0.15);
                borderColor = const Color(0xFF10B981);
                textColor = const Color(0xFF34D399);
                icon = Icons.check_circle_rounded;
              } else if (isSelected && !isCorrect) {
                bgColor = const Color(0xFFF43F5E).withOpacity(0.15);
                borderColor = const Color(0xFFF43F5E);
                textColor = const Color(0xFFFB7185);
                icon = Icons.cancel_rounded;
              }
            }

            return GestureDetector(
              onTap: () => _handleSelect(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: borderColor, width: 2),
                  boxShadow: _isAnswered && (isCorrect || isSelected)
                      ?[BoxShadow(color: borderColor.withOpacity(0.3), blurRadius: 15, spreadRadius: 1)]
                      : [],
                ),
                child: Row(
                  children:[
                    Expanded(
                      child: MentorMarkdown(
                        text: currentQuestion.options[index],
                        selectable: false,
                        textStyle: AppTextStyles.bodyLarge.copyWith(color: textColor, fontWeight: _isAnswered && (isCorrect || isSelected) ? FontWeight.bold : FontWeight.w500),
                      ),
                    ),
                    if (icon != null) Icon(icon, color: borderColor).animate().scale(duration: 300.ms, curve: Curves.easeOutBack),
                  ],
                ),
              ),
            ).animate(key: ValueKey("$_currentIndex-$index")).fadeIn(delay: Duration(milliseconds: index * 100)).slideX(begin: 0.1);
          }),
          const SizedBox(height: 16),
          if (_isAnswered)
            SizedBox(
              height: 55,
              child: ElevatedButton.icon(
                onPressed: _handleNext,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF59E0B), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                label: Text(_currentIndex < widget.questions.length - 1 ? 'Keyingi savol' : 'Natijani ko\'rish', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                icon: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
              ).animate().scale(duration: const Duration(milliseconds: 300), curve: Curves.easeOutBack),
            ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }
}