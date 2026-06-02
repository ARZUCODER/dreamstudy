import 'package:flutter/material.dart';
import '../../domain/entities/test_set_entity.dart';
import 'ai_warning_widget.dart';
import '../../../ranking/presentation/widgets/leaderboard_widget.dart';

class TestOverlayElements extends StatelessWidget {
  final TestSetEntity testSet;
  final bool isSetFinished;
  final String? groupId;
  final bool showAiHelper;
  final bool showRanking;

  const TestOverlayElements({
    super.key,
    required this.testSet,
    required this.isSetFinished,
    required this.groupId,
    required this.showAiHelper,
    required this.showRanking,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(
        children: [
          if (!isSetFinished && showAiHelper)
            Positioned(
              bottom: 20,
              left: 16,
              child: const AiWarningWidget(),
            ),

          if (!isSetFinished && groupId == null && showRanking)
            Positioned(
              top: 12,
              right: 65,
              child: LeaderboardWidget(testSetId: testSet.id),
            ),
        ],
      ),
    );
  }
}