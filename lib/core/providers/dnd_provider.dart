import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum SwipeMode {
  mode1,
  mode2,
}

enum LogoAnimationStyle {
  cosmic,
  aiThinking,
  videoStyle,
}

class DndState {
  final bool showFilters;
  final bool showRanking;
  final bool showSubject;
  final bool showProgress;
  final bool showAiHelper;
  final bool isTimerEnabled;
  final int pauseInterval;
  final SwipeMode swipeMode;
  final LogoAnimationStyle logoStyle;

  // YANGI: Avto-o'chirish sozlamalari
  final bool isAutoAnimOffEnabled;
  final int autoAnimOffDuration;

  DndState({
    this.showFilters = true,
    this.showRanking = true,
    this.showSubject = true,
    this.showProgress = true,
    this.showAiHelper = true,
    this.isTimerEnabled = true,
    this.pauseInterval = 10,
    this.swipeMode = SwipeMode.mode1,
    this.logoStyle = LogoAnimationStyle.cosmic,
    this.isAutoAnimOffEnabled = true,   // Default: yoniq
    this.autoAnimOffDuration = 60,      // Default: 60 sekund
  });

  DndState copyWith({
    bool? showFilters,
    bool? showRanking,
    bool? showSubject,
    bool? showProgress,
    bool? showAiHelper,
    bool? isTimerEnabled,
    int? pauseInterval,
    SwipeMode? swipeMode,
    LogoAnimationStyle? logoStyle,
    bool? isAutoAnimOffEnabled,
    int? autoAnimOffDuration,
  }) {
    return DndState(
      showFilters: showFilters ?? this.showFilters,
      showRanking: showRanking ?? this.showRanking,
      showSubject: showSubject ?? this.showSubject,
      showProgress: showProgress ?? this.showProgress,
      showAiHelper: showAiHelper ?? this.showAiHelper,
      isTimerEnabled: isTimerEnabled ?? this.isTimerEnabled,
      pauseInterval: pauseInterval ?? this.pauseInterval,
      swipeMode: swipeMode ?? this.swipeMode,
      logoStyle: logoStyle ?? this.logoStyle,
      isAutoAnimOffEnabled: isAutoAnimOffEnabled ?? this.isAutoAnimOffEnabled,
      autoAnimOffDuration: autoAnimOffDuration ?? this.autoAnimOffDuration,
    );
  }
}

final dndProvider = StateNotifierProvider<DndNotifier, DndState>((ref) {
  return DndNotifier();
});

class DndNotifier extends StateNotifier<DndState> {
  DndNotifier() : super(DndState()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final modeIndex = prefs.getInt('dnd_swipeModeIndex') ?? 0;
    final logoStyleIndex = prefs.getInt('dnd_logoStyleIndex') ?? 0;

    state = DndState(
      showFilters: prefs.getBool('dnd_showFilters') ?? true,
      showRanking: prefs.getBool('dnd_showRanking') ?? true,
      showSubject: prefs.getBool('dnd_showSubject') ?? true,
      showProgress: prefs.getBool('dnd_showProgress') ?? true,
      showAiHelper: prefs.getBool('dnd_showAiHelper') ?? true,
      isTimerEnabled: prefs.getBool('dnd_isTimerEnabled') ?? true,
      pauseInterval: prefs.getInt('dnd_pauseInterval') ?? 10,
      swipeMode: SwipeMode.values[modeIndex],
      logoStyle: LogoAnimationStyle.values[logoStyleIndex],
      isAutoAnimOffEnabled: prefs.getBool('dnd_isAutoAnimOffEnabled') ?? true,
      autoAnimOffDuration: prefs.getInt('dnd_autoAnimOffDuration') ?? 60,
    );
  }

  Future<void> toggleFilters(bool value) async {
    state = state.copyWith(showFilters: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dnd_showFilters', value);
  }

  Future<void> toggleRanking(bool value) async {
    state = state.copyWith(showRanking: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dnd_showRanking', value);
  }

  Future<void> toggleSubject(bool value) async {
    state = state.copyWith(showSubject: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dnd_showSubject', value);
  }

  Future<void> toggleProgress(bool value) async {
    state = state.copyWith(showProgress: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dnd_showProgress', value);
  }

  Future<void> toggleAiHelper(bool value) async {
    state = state.copyWith(showAiHelper: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dnd_showAiHelper', value);
  }

  Future<void> toggleTimer(bool value) async {
    state = state.copyWith(isTimerEnabled: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dnd_isTimerEnabled', value);
  }

  Future<void> updatePauseInterval(int value) async {
    state = state.copyWith(pauseInterval: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('dnd_pauseInterval', value);
  }

  Future<void> setSwipeMode(SwipeMode mode) async {
    state = state.copyWith(swipeMode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('dnd_swipeModeIndex', mode.index);
  }

  Future<void> setLogoStyle(LogoAnimationStyle style) async {
    state = state.copyWith(logoStyle: style);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('dnd_logoStyleIndex', style.index);
  }

  // YANGI METODLAR: Avto-o'chirishni boshqarish
  Future<void> toggleAutoAnimOff(bool value) async {
    state = state.copyWith(isAutoAnimOffEnabled: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dnd_isAutoAnimOffEnabled', value);
  }

  Future<void> setAutoAnimOffDuration(int seconds) async {
    state = state.copyWith(autoAnimOffDuration: seconds);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('dnd_autoAnimOffDuration', seconds);
  }
}