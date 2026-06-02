import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_text_styles.dart';
import 'mentor_markdown.dart';

class TypingTextEffect extends StatefulWidget {
  final String text;
  const TypingTextEffect({super.key, required this.text});

  @override
  State<TypingTextEffect> createState() => _TypingTextEffectState();
}

class _TypingTextEffectState extends State<TypingTextEffect> {
  String _displayedText = "";
  int _charIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTyping();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTyping() {
    _timer = Timer.periodic(const Duration(milliseconds: 15), (timer) {
      if (_charIndex < widget.text.length) {
        setState(() {
          _charIndex++;
          _displayedText = widget.text.substring(0, _charIndex);
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MentorMarkdown(
      text: "$_displayedText▌",
      selectable: false,
      textStyle: AppTextStyles.bodyMedium.copyWith(
        color: Colors.white,
        height: 1.6,
        fontSize: 15,
      ),
    );
  }
}