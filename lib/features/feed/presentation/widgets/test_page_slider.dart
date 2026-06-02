import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/dnd_provider.dart';
import '../../domain/entities/test_set_entity.dart';
import 'test_question_body.dart';

class TestPageSlider extends ConsumerStatefulWidget {
  final PageController pageController;
  final TestSetEntity testSet;
  final ValueChanged<int> onPageChanged;

  // YANGI O'ZGARUVCHILAR
  final Map<int, int> userAnswers;
  final Set<int> expandedQuestions;
  final void Function(int questionIndex, int optionIndex) onOptionTap;
  final void Function(int questionIndex) onShowAllOptions;
  final void Function(int questionIndex) onShowAi;

  final bool showAiHelper;
  final VoidCallback? onSwipeNextTestSet;
  final VoidCallback? onSwipePrevTestSet;
  final VoidCallback onNextQuestionManual;

  const TestPageSlider({
    super.key,
    required this.pageController,
    required this.testSet,
    required this.onPageChanged,
    required this.userAnswers,
    required this.expandedQuestions,
    required this.onOptionTap,
    required this.onShowAllOptions,
    required this.onShowAi,
    required this.showAiHelper,
    required this.onNextQuestionManual,
    this.onSwipeNextTestSet,
    this.onSwipePrevTestSet,
  });

  @override
  ConsumerState<TestPageSlider> createState() => _TestPageSliderState();
}

class _TestPageSliderState extends ConsumerState<TestPageSlider> {
  bool _isThrottlingScroll = false;
  bool _isWheeling = false;

  void _handlePointerSignal(PointerSignalEvent event) {
    if (event is PointerScrollEvent) {
      if (_isWheeling) return;
      _isWheeling = true;

      if (event.scrollDelta.dy > 0) {
        if (widget.pageController.page! < widget.testSet.questions.length - 1) {
          widget.pageController.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
        } else if (widget.onSwipeNextTestSet != null) {
          widget.onSwipeNextTestSet!();
        }
      } else if (event.scrollDelta.dy < 0) {
        if (widget.pageController.page! > 0) {
          widget.pageController.previousPage(duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
        } else if (widget.onSwipePrevTestSet != null) {
          widget.onSwipePrevTestSet!();
        }
      }

      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) _isWheeling = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dndState = ref.watch(dndProvider);
    final currentScrollAxis = dndState.swipeMode == SwipeMode.mode1 ? Axis.horizontal : Axis.vertical;

    return Listener(
      onPointerSignal: _handlePointerSignal,
      child: NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification notification) {
          if (notification.metrics.axis != currentScrollAxis) return false;

          bool shouldNext = false;
          bool shouldPrev = false;

          if (notification is OverscrollNotification) {
            if (notification.overscroll > 10) shouldNext = true;
            if (notification.overscroll < -10) shouldPrev = true;
          } else if (notification is ScrollUpdateNotification) {
            if (notification.dragDetails != null && notification.metrics.outOfRange) {
              if (notification.metrics.pixels > notification.metrics.maxScrollExtent + 25) shouldNext = true;
              if (notification.metrics.pixels < notification.metrics.minScrollExtent - 25) shouldPrev = true;
            }
          }

          if (shouldNext && !_isThrottlingScroll && widget.onSwipeNextTestSet != null) {
            _isThrottlingScroll = true;
            widget.onSwipeNextTestSet!();
            Future.delayed(const Duration(milliseconds: 800), () {
              if (mounted) _isThrottlingScroll = false;
            });
          } else if (shouldPrev && !_isThrottlingScroll && widget.onSwipePrevTestSet != null) {
            _isThrottlingScroll = true;
            widget.onSwipePrevTestSet!();
            Future.delayed(const Duration(milliseconds: 800), () {
              if (mounted) _isThrottlingScroll = false;
            });
          }

          return false;
        },
        child: PageView.builder(
          controller: widget.pageController,
          scrollDirection: currentScrollAxis,
          physics: const BouncingScrollPhysics(),
          onPageChanged: widget.onPageChanged,
          itemCount: widget.testSet.questions.length,
          itemBuilder: (context, index) {

            // UX BUG FIX: Holat faqat o'zining index'iga qarab chiziladi.
            // Keyingi savol chizilganda u hali mapda yo'q, shuning uchun top-toza chiziladi.
            final question = widget.testSet.questions[index];
            final selectedOption = widget.userAnswers[index];
            final hasAnswered = selectedOption != null;
            final isCorrect = hasAnswered && selectedOption == question.correctIndex;
            final isExpanded = widget.expandedQuestions.contains(index);

            // Options collapse logic
            final bool optionsCollapsed = hasAnswered && !isExpanded;

            return TestQuestionBody(
              question: question,
              selectedOptionIndex: selectedOption,
              showResult: hasAnswered,
              isAnswerCorrect: isCorrect,
              optionsCollapsed: optionsCollapsed,
              onOptionTap: (optIndex) => widget.onOptionTap(index, optIndex),
              onShowAllOptions: () => widget.onShowAllOptions(index),
              onShowAi: () => widget.onShowAi(index),
              showAiHelper: widget.showAiHelper,
              onNextPressed: widget.onNextQuestionManual,
              isLastQuestion: index == widget.testSet.questions.length - 1,
            );
          },
        ),
      ),
    );
  }
}