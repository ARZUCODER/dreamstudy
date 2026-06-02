import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/dnd_provider.dart';
import '../../../../core/providers/idle_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../profile/data/repositories/user_repository_impl.dart';
import '../../../ranking/data/repositories/ranking_repository_impl.dart';
import '../../../ranking/domain/entities/leaderboard_entry_entity.dart';
import '../../../group_duel/presentation/providers/group_providers.dart';
import '../../domain/entities/test_set_entity.dart';
import '../../../history/domain/entities/test_result_entity.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../ai_mentor/presentation/widgets/ai_explanation_sheet.dart';
import 'test_result_card.dart';
import 'test_set_body.dart';
import 'test_overlay_elements.dart';
import 'tutorial_overlay.dart';
import '../../../smart_pause/presentation/widgets/smart_pause_dialog.dart';

class TestSetView extends ConsumerStatefulWidget {
  final TestSetEntity testSet;
  final String? groupId;
  final bool isActive;
  final VoidCallback? onGoNext;
  final VoidCallback? onSwipeNextTestSet;
  final VoidCallback? onSwipePrevTestSet;
  final VoidCallback? onOptionSelected;

  const TestSetView({
    super.key,
    required this.testSet,
    this.groupId,
    this.isActive = true,
    this.onGoNext,
    this.onSwipeNextTestSet,
    this.onSwipePrevTestSet,
    this.onOptionSelected,
  });

  @override
  ConsumerState<TestSetView> createState() => _TestSetViewState();
}

class _TestSetViewState extends ConsumerState<TestSetView> with TickerProviderStateMixin, AutomaticKeepAliveClientMixin, WidgetsBindingObserver {
  late PageController _pageController;
  late AnimationController _timerController;
  Timer? _realTimer;
  DateTime? _targetEndTime;
  int _currentDurationSec = 30;

  int _currentIndex = 0;
  // Barcha javoblar va kengaytirilgan(ko'rilgan) variantlar tarixi shu yerda saqlanadi
  final Map<int, int> _userAnswers = {};
  final Set<int> _expandedQuestions = {};

  int _score = 0;
  bool _isSetFinished = false;
  bool _showTutorial = false;
  int _correctAnswers = 0;
  int _incorrectAnswers = 0;
  DateTime? _testStartTime;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pageController = PageController();
    _timerController = AnimationController(vsync: this, duration: const Duration(seconds: 1));
    _testStartTime = DateTime.now();
    _checkFirstTime();
    if (widget.isActive) _startQuestionTimer();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && widget.isActive && !_isSetFinished && !_userAnswers.containsKey(_currentIndex)) {
      _syncTimer();
    }
  }

  @override
  void didUpdateWidget(TestSetView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive != oldWidget.isActive) {
      if (widget.isActive) {
        final isIdle = ref.read(idleProvider);
        if (!isIdle && !_userAnswers.containsKey(_currentIndex) && !_isSetFinished) {
          _syncTimer();
        }
      } else {
        _realTimer?.cancel();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _realTimer?.cancel();
    _pageController.dispose();
    _timerController.dispose();
    super.dispose();
  }

  void _syncTimer() {
    if (_targetEndTime != null) {
      final now = DateTime.now();
      if (now.isAfter(_targetEndTime!)) {
        if (mounted) _handleOptionTap(_currentIndex, -1);
      } else {
        _startRealTimer();
      }
    }
  }

  void _startQuestionTimer() {
    final dndState = ref.read(dndProvider);
    if (!dndState.isTimerEnabled) {
      if (mounted) _timerController.value = 1.0;
      _realTimer?.cancel();
      return;
    }
    final isIdle = ref.read(idleProvider);
    if (isIdle) return;

    _currentDurationSec = widget.testSet.questions[_currentIndex].timeLimitSec;
    if (_currentDurationSec <= 0) _currentDurationSec = 30;

    _targetEndTime = DateTime.now().add(Duration(seconds: _currentDurationSec));
    _startRealTimer();
  }

  void _startRealTimer() {
    _realTimer?.cancel();
    _realTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (_targetEndTime == null || !mounted) {
        timer.cancel();
        return;
      }
      final now = DateTime.now();
      final diff = _targetEndTime!.difference(now).inMilliseconds;

      if (diff <= 0) {
        if (mounted) {
          _timerController.value = 1.0;
          _handleOptionTap(_currentIndex, -1);
        }
        timer.cancel();
      } else {
        if (mounted) {
          _timerController.value = 1.0 - (diff / (_currentDurationSec * 1000));
        }
      }
    });
  }

  void _onPageChanged(int index) {
    if (mounted) {
      setState(() {
        _currentIndex = index;
        if (_userAnswers.containsKey(index)) {
          _realTimer?.cancel();
        } else {
          if (widget.isActive) _startQuestionTimer();
        }
      });
      _checkMindfulPauseAndNudge(index);
    }
  }

  Future<void> _checkMindfulPauseAndNudge(int index) async {
    final dndState = ref.read(dndProvider);
    if (index > 0 && index % dndState.pauseInterval == 0 && !_userAnswers.containsKey(index)) {
      _realTimer?.cancel();
      await showSmartPauseDialog(context, widget.testSet.categoryId);
      if (mounted && !_userAnswers.containsKey(index)) _syncTimer();
    }

    final user = ref.read(authStateChangesProvider).value;
    final hasCompletedOnboarding = ref.read(localOnboardingProvider).value ?? false;

    if (user == null && !hasCompletedOnboarding && index == 3 && !_userAnswers.containsKey(index)) {
      _realTimer?.cancel();
      await _showGuestOnboardingNudge();
      if (mounted && !_userAnswers.containsKey(index)) _syncTimer();
    }

    if (user == null && hasCompletedOnboarding && index == 6) {
      final prefs = await SharedPreferences.getInstance();
      final lastPrompt = prefs.getString('last_login_nudge');
      final today = DateTime.now().toIso8601String().split('T')[0];

      if (lastPrompt != today) {
        await prefs.setString('last_login_nudge', today);
        _realTimer?.cancel();
        if (mounted) await _showSmartLoginNudge();
        if (mounted && !_userAnswers.containsKey(index)) _syncTimer();
      }
    }
  }

  Future<void> _showGuestOnboardingNudge() async {
    return showModalBottomSheet(
        context: context, isScrollControlled: true, isDismissible: false, enableDrag: false, backgroundColor: Colors.transparent,
        builder: (context) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(color: Color(0xFF0F172A), borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children:[
                const Text("🎉", style: TextStyle(fontSize: 60)), const SizedBox(height: 16),
                Text("Ajoyib natija!", style: AppTextStyles.h1.copyWith(color: Colors.white), textAlign: TextAlign.center), const SizedBox(height: 12),
                Text("Lentangizni o'zingizga moslashtirish uchun o'zingizning asosiy fanlaringizni tanlang.", textAlign: TextAlign.center, style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF94A3B8))), const SizedBox(height: 24),
                SizedBox(width: double.infinity, height: 55, child: ElevatedButton.icon(onPressed: () { Navigator.pop(context); context.push('/onboarding'); }, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF38BDF8)), icon: const Icon(Icons.school_rounded, color: Colors.white), label: const Text("Fanlarni tanlash", style: TextStyle(color: Colors.white)))), const SizedBox(height: 16),
                TextButton(onPressed: () => Navigator.pop(context), child: const Text("Hozir emas", style: TextStyle(color: Color(0xFF94A3B8)))),
              ],
            ),
          );
        }
    );
  }

  Future<void> _showSmartLoginNudge() async {
    Timer? closeTimer;
    return showModalBottomSheet(
        context: context, isScrollControlled: true, isDismissible: false, enableDrag: false, backgroundColor: Colors.transparent,
        builder: (context) {
          return StatefulBuilder(
              builder: (context, setState) {
                closeTimer ??= Timer(const Duration(seconds: 10), () { if (mounted && Navigator.canPop(context)) Navigator.pop(context); });
                return Container(
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(color: Color(0xFF0F172A), borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children:[
                      const Icon(Icons.cloud_done_rounded, size: 60, color: Color(0xFF10B981)), const SizedBox(height: 16),
                      Text("Saqlanmagan bilim — yo'qolgan bilim! 🧠", style: AppTextStyles.h2.copyWith(color: Colors.white), textAlign: TextAlign.center), const SizedBox(height: 12),
                      Text("Siz ajoyib ketyapsiz! Natijalarni saqlab qolish va 1 oylik tekin PREMIUM olish uchun tizimga kiring.", textAlign: TextAlign.center, style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF94A3B8))), const SizedBox(height: 24),
                      SizedBox(width: double.infinity, height: 55, child: ElevatedButton.icon(onPressed: () { closeTimer?.cancel(); Navigator.pop(context); context.push('/login'); }, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF38BDF8)), icon: const Icon(Icons.g_mobiledata, size: 30, color: Colors.white), label: const Text("Google orqali 1 soniyada kirish", style: TextStyle(color: Colors.white)))), const SizedBox(height: 16),
                      TextButton(onPressed: () { closeTimer?.cancel(); Navigator.pop(context); }, child: const Text("Hozir emas, testni davom ettiraman", style: TextStyle(color: Color(0xFF94A3B8)))),
                    ],
                  ),
                );
              }
          );
        }
    ).then((_) => closeTimer?.cancel());
  }

  Future<void> _checkFirstTime() async {
    final prefs = await SharedPreferences.getInstance();
    final bool seen = prefs.getBool('seen_swipe_tutorial_v2') ?? false;
    if (!seen && mounted) setState(() => _showTutorial = true);
  }

  void _closeTutorial() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seen_swipe_tutorial_v2', true);
    if (mounted) setState(() => _showTutorial = false);
  }

  // BUG FIX: Savol indeksi bo'yicha javobni qabul qiladi
  void _handleOptionTap(int questionIndex, int optionIndex) {
    if (_userAnswers.containsKey(questionIndex) || !mounted) return;

    if (questionIndex == _currentIndex) {
      _realTimer?.cancel();
    }

    if (widget.onOptionSelected != null) {
      widget.onOptionSelected!();
    }

    final currentQuestion = widget.testSet.questions[questionIndex];
    final isCorrect = optionIndex == currentQuestion.correctIndex;

    setState(() {
      _userAnswers[questionIndex] = optionIndex;
      if (isCorrect) {
        _correctAnswers++;
        _score++;
      } else {
        _incorrectAnswers++;
      }
    });

    ref.read(historyRepositoryProvider).saveTestResult(
      TestResultEntity(testId: currentQuestion.id, categoryId: widget.testSet.categoryId, userSelectedOptionIndex: optionIndex, isCorrect: isCorrect),
    );

    if (widget.groupId != null) {
      final user = ref.read(authStateChangesProvider).value;
      if (user != null) {
        ref.read(groupNotifierProvider.notifier).updateUserProgress(
          widget.groupId!,
          user.uid,
          newScore: _score,
          newProgress: _userAnswers.length,
        );
      }
    }
  }

  void _nextQuestionManual() {
    if (_currentIndex < widget.testSet.questions.length - 1) {
      _pageController.animateToPage(_currentIndex + 1, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    } else {
      _finishSet();
    }
  }

  void _finishSet() {
    if (mounted) setState(() => _isSetFinished = true);
    _submitScoreToLeaderboard();

    if (widget.groupId != null) {
      final user = ref.read(authStateChangesProvider).value;
      if (user != null) {
        ref.read(groupNotifierProvider.notifier).finishTestForUser(widget.groupId!, user.uid);
      }
    }
  }

  void _submitScoreToLeaderboard() async {
    final user = ref.read(authStateChangesProvider).value;
    final userProfile = ref.read(currentUserProvider).value;

    if (user != null && userProfile != null) {
      final timeTaken = DateTime.now().difference(_testStartTime!);
      final entry = LeaderboardEntryEntity(
        userId: user.uid,
        userName: userProfile.displayName ?? user.email!.split('@').first,
        userAvatarUrl: userProfile.photoUrl,
        score: _score,
        totalQuestions: widget.testSet.questions.length,
        timeTaken: timeTaken,
        timestamp: DateTime.now(),
      );

      try {
        await ref.read(rankingRepositoryProvider).submitScore(testSetId: widget.testSet.id, entry: entry);
      } catch (e) {}
    }
  }

  void _showAi(int questionIndex) {
    final currentQuestion = widget.testSet.questions[questionIndex];
    final selectedIdx = _userAnswers[questionIndex];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AiExplanationSheet(
          question: currentQuestion.question,
          userAnswer: selectedIdx != null && selectedIdx >= 0 ? currentQuestion.options[selectedIdx] : "Vaqt tugadi",
          correctAnswer: currentQuestion.options[currentQuestion.correctIndex]
      ),
    );
  }

  void _resetTest() {
    if (mounted) {
      setState(() {
        _isSetFinished = false;
        _currentIndex = 0;
        _score = 0;
        _userAnswers.clear();
        _expandedQuestions.clear();
        _correctAnswers = 0;
        _incorrectAnswers = 0;
        _testStartTime = DateTime.now();
      });
    }
    _pageController.jumpToPage(0);
    if (widget.isActive) _startQuestionTimer();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    ref.listen<bool>(idleProvider, (prev, isIdle) {
      if (isIdle) {
        _realTimer?.cancel();
      } else {
        final isTimerEnabled = ref.read(dndProvider).isTimerEnabled;
        if (isTimerEnabled && widget.isActive && !_isSetFinished && !_userAnswers.containsKey(_currentIndex)) {
          _syncTimer();
        }
      }
    });

    ref.listen<DndState>(dndProvider, (prev, next) {
      if (prev != null && prev.isTimerEnabled != next.isTimerEnabled) {
        if (next.isTimerEnabled) {
          if (widget.isActive && !_userAnswers.containsKey(_currentIndex) && !_isSetFinished && !ref.read(idleProvider)) {
            _startQuestionTimer();
          }
        } else {
          _timerController.value = 1.0;
          _realTimer?.cancel();
        }
      }
    });

    final dndState = ref.watch(dndProvider);

    return Stack(
      children:[
        Scaffold(
          backgroundColor: Colors.transparent,
          body: Stack(
            children:[
              _isSetFinished
                  ? TestResultCard(
                testSetId: widget.testSet.id,
                title: widget.testSet.title,
                score: _score,
                totalQuestions: widget.testSet.questions.length,
                timeTakenMillis: DateTime.now().difference(_testStartTime!).inMilliseconds,
                onRetry: _resetTest,
                onNext: widget.onGoNext,
                onExit: () { if (Navigator.canPop(context)) Navigator.pop(context); },
                groupId: widget.groupId,
              )
                  : TestSetBody(
                testSet: widget.testSet,
                groupId: widget.groupId,
                dndState: dndState,
                timerController: _timerController,
                currentIndex: _currentIndex,
                correctAnswers: _correctAnswers,
                incorrectAnswers: _incorrectAnswers,
                pageController: _pageController,
                onPageChanged: _onPageChanged,
                userAnswers: _userAnswers,         // YANGI: Map uzatilyapti
                expandedQuestions: _expandedQuestions, // YANGI: Kengayishlar xaritasi
                onOptionTap: (qIndex, optIndex) => _handleOptionTap(qIndex, optIndex), // YANGI
                onShowAllOptions: (qIndex) {
                  if(mounted) setState(() => _expandedQuestions.add(qIndex));
                },
                onShowAi: (qIndex) => _showAi(qIndex),
                onSwipeNextTestSet: widget.onSwipeNextTestSet,
                onSwipePrevTestSet: widget.onSwipePrevTestSet,
                onNextQuestionManual: _nextQuestionManual,
              ),
              TestOverlayElements(
                testSet: widget.testSet,
                isSetFinished: _isSetFinished,
                groupId: widget.groupId,
                showAiHelper: dndState.showAiHelper,
                showRanking: dndState.showRanking,
              ),
            ],
          ),
        ),
        if (_showTutorial) TutorialOverlay(onClose: _closeTutorial),
      ],
    );
  }
}