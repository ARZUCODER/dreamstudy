import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../profile/data/repositories/user_repository_impl.dart';
import '../../../ranking/data/repositories/ranking_repository_impl.dart';
import '../../../ranking/domain/entities/leaderboard_entry_entity.dart';
import '../../../group_duel/presentation/providers/group_providers.dart';

class TestResultCard extends ConsumerStatefulWidget {
  final String testSetId;
  final String title;
  final int score;
  final int totalQuestions;
  final int timeTakenMillis;
  final VoidCallback onRetry;
  final VoidCallback? onNext;
  final VoidCallback onExit;
  final String? groupId;

  const TestResultCard({
    super.key,
    required this.testSetId,
    required this.title,
    required this.score,
    required this.totalQuestions,
    required this.timeTakenMillis,
    required this.onRetry,
    this.onNext,
    required this.onExit,
    this.groupId,
  });

  @override
  ConsumerState<TestResultCard> createState() => _TestResultCardState();
}

class _TestResultCardState extends ConsumerState<TestResultCard> {
  List<LeaderboardEntryEntity>? _top3;
  int? _myRank;
  bool _isLoadingRank = true;
  Timer? _autoNextTimer;
  int _countdown = 5;
  bool _isTimerActive = false;

  @override
  void initState() {
    super.initState();
    if (widget.groupId == null) {
      _loadRankingData();
    }
    _updateStreak();

    if (widget.onNext != null) {
      _startAutoNextTimer();
    }
  }

  void _updateStreak() {
    final user = ref.read(authStateChangesProvider).value;
    if (user != null) {
      ref.read(authNotifierProvider.notifier).updateStreakOnLogin(user.uid);
    }
  }

  void _startAutoNextTimer() {
    setState(() {
      _isTimerActive = true;
      _countdown = 5;
    });

    _autoNextTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_countdown > 1) {
          _countdown--;
        } else {
          timer.cancel();
          _isTimerActive = false;
          widget.onNext!();
        }
      });
    });
  }

  void _cancelTimer() {
    if (_autoNextTimer != null && _autoNextTimer!.isActive) {
      _autoNextTimer!.cancel();
      setState(() {
        _isTimerActive = false;
      });
    }
  }

  Future<void> _loadRankingData() async {
    final repo = ref.read(rankingRepositoryProvider);
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      final top3 = await repo.getTopN(widget.testSetId, 3);
      final myRank = await repo.getUserRank(widget.testSetId, widget.score, widget.timeTakenMillis);

      if (mounted) {
        setState(() {
          _top3 = top3;
          _myRank = myRank;
          _isLoadingRank = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingRank = false);
    }
  }

  void _showAllLeaderboard() {
    _cancelTimer();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PaginatedLeaderboardSheet(testSetId: widget.testSetId),
    );
  }

  void _shareResult() {
    _cancelTimer();
    final percentage = widget.totalQuestions == 0 ? 0 : (widget.score / widget.totalQuestions * 100).toInt();
    final text = "Men Dreamstudy ilovasida '${widget.title}' bo'yicha $percentage% natija ko'rsatdim! 🔥 Siz ham bilimingizni sinab ko'ring!\n\nhttps://dreamstudy.uz";
    Share.share(text);
  }

  @override
  void dispose() {
    _autoNextTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final percentage = widget.totalQuestions == 0 ? 0.0 : (widget.score / widget.totalQuestions) * 100;
    Color resultColor = percentage >= 80 ? AppColors.success : (percentage >= 50 ? AppColors.warning : AppColors.error);
    final userProfile = ref.watch(currentUserProvider).value;

    return GestureDetector(
      onPanDown: (_) => _cancelTimer(),
      behavior: HitTestBehavior.opaque,
      child: Center(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: resultColor.withOpacity(0.5), width: 2),
                boxShadow:[
                  BoxShadow(color: resultColor.withOpacity(0.15), blurRadius: 30, spreadRadius: 5)
                ]
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children:[
                if (userProfile != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children:[
                        const Text("🔥", style: TextStyle(fontSize: 24)),
                        const SizedBox(width: 8),
                        Text("${userProfile.currentStreak} kun", style: AppTextStyles.bodyLarge.copyWith(color: AppColors.error, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),

                Icon(
                    percentage >= 80 ? Icons.emoji_events_rounded : Icons.sentiment_satisfied_rounded,
                    size: 80,
                    color: resultColor
                ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
                const SizedBox(height: 16),
                Text(widget.title, style: AppTextStyles.h1.copyWith(color: Colors.white), textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text("Natija: ${widget.score} / ${widget.totalQuestions}", style: AppTextStyles.h1.copyWith(color: resultColor, fontSize: 32)),

                const Divider(height: 30, color: Color(0xFF334155)),

                if (widget.groupId != null)
                  _buildDuelLeaderboard()
                else if (_isLoadingRank)
                  const CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF38BDF8))
                else if (_top3 != null && _top3!.isNotEmpty) ...[
                    _buildTop3Podium(),
                    const SizedBox(height: 15),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF38BDF8).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _myRank != null && _myRank! > 0 ? "Sizning o'rningiz: #$_myRank" : "Reyting hisoblanmadi",
                        style: AppTextStyles.bodyLarge.copyWith(color: const Color(0xFF38BDF8), fontWeight: FontWeight.bold),
                      ),
                    ),
                    TextButton(
                      onPressed: _showAllLeaderboard,
                      child: const Text("Barchasini ko'rish", style: TextStyle(color: Color(0xFF94A3B8), decoration: TextDecoration.underline)),
                    ),
                  ],

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _shareResult,
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF38BDF8)),
                    icon: const Icon(Icons.share_rounded, color: Colors.white),
                    label: const Text("Natijani ulashish", style: TextStyle(color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 12),

                if (widget.onNext != null) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _cancelTimer();
                        widget.onNext!();
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF59E0B)),
                      icon: const Icon(Icons.arrow_downward_rounded, color: Colors.white),
                      label: Text(_isTimerActive ? "Keyingi testlar (${_countdown}s)" : "Keyingi testlar", style: const TextStyle(color: Colors.white)),
                    ),
                  ),
                  if (_isTimerActive)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text("To'xtatish uchun ekranga teging", style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF94A3B8), fontSize: 11))
                          .animate().fade(duration: 500.ms).shimmer(delay: 500.ms),
                    ),
                ],

                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      _cancelTimer();
                      widget.onRetry();
                    },
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFF334155))),
                    icon: const Icon(Icons.refresh, color: Colors.white),
                    label: const Text("Qayta ishlash", style: TextStyle(color: Colors.white)),
                  ),
                ),

                if (widget.onNext == null)
                  TextButton(
                    onPressed: widget.onExit,
                    child: Text("Chiqish", style: Theme.of(context).textTheme.bodySmall?.copyWith(color: const Color(0xFF94A3B8))),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDuelLeaderboard() {
    final membersAsync = ref.watch(groupMembersStreamProvider(widget.groupId!));

    return membersAsync.when(
      data: (members) {
        if (members.isEmpty) return const SizedBox.shrink();

        final sortedMembers = List.of(members)..sort((a, b) => b.score.compareTo(a.score));
        final topMembers = sortedMembers.take(3).toList();

        return Column(
          children:[
            const Text("Jonli Duel Natijalari", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children:[
                if (topMembers.length > 1) _buildDuelPodiumItem(topMembers[1], 2, 40, const Color(0xFF94A3B8)),
                const SizedBox(width: 10),
                _buildDuelPodiumItem(topMembers[0], 1, 55, const Color(0xFFFBBF24)),
                const SizedBox(width: 10),
                if (topMembers.length > 2) _buildDuelPodiumItem(topMembers[2], 3, 35, const Color(0xFFCD7F32)),
              ],
            ).animate().slideY(begin: 0.5, duration: 400.ms),
          ],
        );
      },
      loading: () => const CircularProgressIndicator(color: Color(0xFF38BDF8)),
      error: (e, s) => Text("Xatolik: $e", style: const TextStyle(color: Colors.red)),
    );
  }

  Widget _buildDuelPodiumItem(dynamic member, int position, double radius, Color color) {
    return Column(
      children:[
        Text("#$position", style: AppTextStyles.bodyLarge.copyWith(color: color, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Stack(
          alignment: Alignment.bottomRight,
          children:[
            CircleAvatar(
              radius: radius / 2,
              backgroundColor: color.withOpacity(0.2),
              child: Text(member.name.substring(0, 1).toUpperCase(), style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            ),
            if (member.isFinished)
              Container(
                decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                child: const Icon(Icons.check_circle, color: Colors.green, size: 16),
              ),
          ],
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: 60,
          child: Text(member.name, style: AppTextStyles.bodySmall.copyWith(color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
        ),
        Text("${member.score}", style: AppTextStyles.bodyMedium.copyWith(color: color, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildTop3Podium() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children:[
        if (_top3!.length > 1) _buildPodiumItem(_top3![1], 2, 40, const Color(0xFF94A3B8)),
        const SizedBox(width: 10),
        _buildPodiumItem(_top3![0], 1, 55, const Color(0xFFFBBF24)),
        const SizedBox(width: 10),
        if (_top3!.length > 2) _buildPodiumItem(_top3![2], 3, 35, const Color(0xFFCD7F32)),
      ],
    ).animate().slideY(begin: 0.5, duration: 400.ms);
  }

  Widget _buildPodiumItem(LeaderboardEntryEntity entry, int position, double radius, Color color) {
    return Column(
      children:[
        Text("#$position", style: AppTextStyles.bodyLarge.copyWith(color: color, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        CircleAvatar(
          radius: radius / 2,
          backgroundColor: color.withOpacity(0.2),
          child: Text(entry.userName.substring(0, 1).toUpperCase(), style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: 60,
          child: Text(entry.userName, style: AppTextStyles.bodySmall.copyWith(color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
        ),
        Text("${entry.score}", style: AppTextStyles.bodyMedium.copyWith(color: color, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class PaginatedLeaderboardSheet extends ConsumerStatefulWidget {
  final String testSetId;
  const PaginatedLeaderboardSheet({super.key, required this.testSetId});

  @override
  ConsumerState<PaginatedLeaderboardSheet> createState() => _PaginatedLeaderboardSheetState();
}

class _PaginatedLeaderboardSheetState extends ConsumerState<PaginatedLeaderboardSheet> {
  final ScrollController _scrollController = ScrollController();
  final List<LeaderboardEntryEntity> _items =[];
  DocumentSnapshot? _lastDoc;
  bool _isLoading = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _fetchMore();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 100) {
        _fetchMore();
      }
    });
  }

  Future<void> _fetchMore() async {
    if (_isLoading || !_hasMore) return;
    setState(() => _isLoading = true);

    try {
      final result = await ref.read(rankingRepositoryProvider).getPaginatedLeaderboard(
        widget.testSetId,
        lastDocument: _lastDoc,
        limit: 10,
      );

      final newItems = result['entries'] as List<LeaderboardEntryEntity>;
      _lastDoc = result['lastDocument'] as DocumentSnapshot?;

      if (mounted) {
        setState(() {
          _items.addAll(newItems);
          if (newItems.length < 10) _hasMore = false;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children:[
          const SizedBox(height: 16),
          Container(width: 40, height: 5, decoration: BoxDecoration(color: const Color(0xFF334155), borderRadius: BorderRadius.circular(10))),
          const SizedBox(height: 16),
          Text("To'liq Reyting", style: AppTextStyles.h1.copyWith(color: Colors.white)),
          const Divider(color: Color(0xFF334155)),
          Expanded(
            child: _items.isEmpty && _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF38BDF8)))
                : ListView.builder(
              controller: _scrollController,
              itemCount: _items.length + (_hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _items.length) {
                  return const Center(child: Padding(padding: EdgeInsets.all(16.0), child: CircularProgressIndicator(color: Color(0xFF38BDF8))));
                }
                final entry = _items[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFF38BDF8).withOpacity(0.1),
                    child: Text("${index + 1}", style: const TextStyle(color: Color(0xFF38BDF8), fontWeight: FontWeight.bold)),
                  ),
                  title: Text(entry.userName, style: AppTextStyles.bodyLarge.copyWith(color: Colors.white)),
                  subtitle: Text("${(entry.timeTaken.inSeconds)} soniya sarfladi", style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF94A3B8))),
                  trailing: Text("${entry.score} ball", style: AppTextStyles.h2.copyWith(color: const Color(0xFF10B981))),
                ).animate().fadeIn(duration: 300.ms);
              },
            ),
          ),
        ],
      ),
    );
  }
}