import 'dart:typed_data';

class MentorMessage {
  final String id;
  final bool isUser;
  final String text;
  final Uint8List? imageBytes;
  final bool isTyping;

  MentorMessage({
    required this.id,
    required this.isUser,
    this.text = '',
    this.imageBytes,
    this.isTyping = false,
  });

  MentorMessage copyWith({
    String? id,
    bool? isUser,
    String? text,
    Uint8List? imageBytes,
    bool? isTyping,
  }) {
    return MentorMessage(
      id: id ?? this.id,
      isUser: isUser ?? this.isUser,
      text: text ?? this.text,
      imageBytes: imageBytes ?? this.imageBytes,
      isTyping: isTyping ?? this.isTyping,
    );
  }
}