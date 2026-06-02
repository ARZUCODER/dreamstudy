import 'package:flutter/material.dart';
import '../../../../core/providers/dnd_provider.dart';
import '../../domain/entities/test_set_entity.dart';
import '../../../group_duel/presentation/widgets/duel_live_score_bar.dart';
import 'test_header_widget.dart';
import 'test_page_slider.dart';

class TestSetBody extends StatelessWidget {
  final TestSetEntity testSet;
  final String? groupId;
  final DndState dndState;
  final AnimationController timerController;
  final int currentIndex;
  final int correctAnswers;
  final int incorrectAnswers;
  final PageController pageController;
  final ValueChanged<int> onPageChanged;

  final Map<int, int> userAnswers;
  final Set<int> expandedQuestions;
  final void Function(int questionIndex, int optionIndex) onOptionTap;
  final void Function(int questionIndex) onShowAllOptions;
  final void Function(int questionIndex) onShowAi;

  final VoidCallback? onSwipeNextTestSet;
  final VoidCallback? onSwipePrevTestSet;
  final VoidCallback onNextQuestionManual;

  const TestSetBody({
    super.key,
    required this.testSet,
    this.groupId,
    required this.dndState,
    required this.timerController,
    required this.currentIndex,
    required this.correctAnswers,
    required this.incorrectAnswers,
    required this.pageController,
    required this.onPageChanged,
    required this.userAnswers,
    required this.expandedQuestions,
    required this.onOptionTap,
    required this.onShowAllOptions,
    required this.onShowAi,
    required this.onNextQuestionManual,
    this.onSwipeNextTestSet,
    this.onSwipePrevTestSet,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (dndState.showSubject || dndState.showProgress || dndState.showRanking)
          TestHeaderWidget(
            testSetId: testSet.id,
            categoryId: testSet.categoryId,
            timerController: timerController,
            currentIndex: currentIndex,
            totalQuestions: testSet.questions.length,
            correctAnswers: correctAnswers,
            incorrectAnswers: incorrectAnswers,
            showSubject: dndState.showSubject,
            showProgress: dndState.showProgress,
            showRanking: dndState.showRanking,
            groupId: groupId,
          ),

        if (groupId != null && dndState.showRanking)
          DuelLiveScoreBar(groupId: groupId!),

        Expanded(
          child: TestPageSlider(
            pageController: pageController,
            testSet: testSet,
            onPageChanged: onPageChanged,
            userAnswers: userAnswers,
            expandedQuestions: expandedQuestions,
            onOptionTap: onOptionTap,
            onShowAllOptions: onShowAllOptions,
            onShowAi: onShowAi,
            showAiHelper: dndState.showAiHelper,
            onNextQuestionManual: onNextQuestionManual,
            onSwipeNextTestSet: onSwipeNextTestSet,
            onSwipePrevTestSet: onSwipePrevTestSet,
          ),
        ),
      ],
    );
  }
}