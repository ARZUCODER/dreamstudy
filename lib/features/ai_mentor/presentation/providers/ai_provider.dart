import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/ai_remote_datasource.dart';

class AiParams {
  final String question;
  final String userAnswer;
  final String correctAnswer;

  AiParams({required this.question, required this.userAnswer, required this.correctAnswer});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is AiParams &&
              runtimeType == other.runtimeType &&
              question == other.question &&
              userAnswer == other.userAnswer &&
              correctAnswer == other.correctAnswer;

  @override
  int get hashCode => question.hashCode ^ userAnswer.hashCode ^ correctAnswer.hashCode;
}

class ChatMessage {
  final String text;
  final bool isUser;
  final bool isTyping;

  ChatMessage({required this.text, required this.isUser, this.isTyping = false});
}

final aiRemoteDataSourceProvider = Provider<AiRemoteDataSource>((ref) {
  return AiRemoteDataSource();
});

final aiChatProvider = StateNotifierProvider.family<AiChatNotifier, AsyncValue<List<ChatMessage>>, AiParams>((ref, params) {
  return AiChatNotifier(ref.read(aiRemoteDataSourceProvider), params);
});

class AiChatNotifier extends StateNotifier<AsyncValue<List<ChatMessage>>> {
  final AiRemoteDataSource _dataSource;
  final AiParams _params;

  AiChatNotifier(this._dataSource, this._params) : super(const AsyncValue.loading()) {
    _getInitialExplanation();
  }

  Future<void> _getInitialExplanation() async {
    try {
      final explanation = await _dataSource.getExplanation(
        question: _params.question,
        userAnswer: _params.userAnswer,
        correctAnswer: _params.correctAnswer,
      );
      state = AsyncValue.data([ChatMessage(text: explanation, isUser: false, isTyping: true)]);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> askFollowUpQuestion(String newQuestion) async {
    if (state is! AsyncData) return;
    final currentMessages = state.value!;

    final updatedMessages = currentMessages.map((m) => ChatMessage(text: m.text, isUser: m.isUser, isTyping: false)).toList();
    final newMessages =[...updatedMessages, ChatMessage(text: newQuestion, isUser: true, isTyping: false)];

    state = AsyncValue.data([...newMessages, ChatMessage(text: "loading...", isUser: false, isTyping: true)]);

    try {
      final history = updatedMessages.map((m) => {'role': m.isUser ? 'user' : 'model', 'text': m.text}).toList();

      final response = await _dataSource.sendChatMessage(
        mainQuestion: _params.question,
        userAnswer: _params.userAnswer,
        correctAnswer: _params.correctAnswer,
        chatHistory: history,
        newQuestion: newQuestion,
      );

      state = AsyncValue.data([...newMessages, ChatMessage(text: response, isUser: false, isTyping: true)]);
    } catch (e) {
      state = AsyncValue.data([...newMessages, ChatMessage(text: "Xatolik: $e", isUser: false, isTyping: false)]);
    }
  }
}