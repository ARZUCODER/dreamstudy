import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:markdown/markdown.dart' as md;

class MentorMarkdown extends StatelessWidget {
  final String text;
  final TextStyle? textStyle;
  final bool selectable;

  const MentorMarkdown({
    super.key,
    required this.text,
    this.textStyle,
    this.selectable = true,
  });

  String _formatMath(String input) {
    if (input.contains(r'$')) return input;

    String res = input;

    res = res.replaceAllMapped(RegExp(r'sqrt\(([^)]+)\)'), (m) => r'\sqrt{' + m[1]! + '}');
    res = res.replaceAllMapped(RegExp(r'cbrt\(([^)]+)\)'), (m) => r'\sqrt[3]{' + m[1]! + '}');

    bool looksLikeText = RegExp(r'[a-zA-Z]{4,}').hasMatch(res.replaceAll(RegExp(r'\\sqrt|sin|cos|tan|log|ln'), ''));

    if (!looksLikeText && RegExp(r'[\d\+\-\/\^\=\\]').hasMatch(res)) {
      res = res.replaceAll('*', r'\times ');
      return '\$\$' + res + '\$\$';
    }

    if (res.contains(': ')) {
      int colonIndex = res.lastIndexOf(': ');
      String left = res.substring(0, colonIndex);
      String right = res.substring(colonIndex + 2);

      bool rightLooksLikeText = RegExp(r'[a-zA-Z]{4,}').hasMatch(right.replaceAll(RegExp(r'\\sqrt|sin|cos|tan|log|ln'), ''));
      if (!rightLooksLikeText && RegExp(r'[\d\+\-\/\^\=\\]').hasMatch(right)) {
        right = right.replaceAll('*', r'\times ');
        return left + ':\n\n\$\$' + right + '\$\$';
      }
    }

    res = res.replaceAllMapped(RegExp(r'(\\sqrt(?:\[\d+\])?\{[^}]+\})'), (m) => r'$' + m[1]! + r'$');
    return res;
  }

  @override
  Widget build(BuildContext context) {
    final defaultColor = textStyle?.color ?? const Color(0xFFE2E8F0);
    final defaultFontSize = textStyle?.fontSize ?? 15.0;
    final defaultFontWeight = textStyle?.fontWeight ?? FontWeight.normal;
    final formattedText = _formatMath(text);

    return MarkdownBody(
      data: formattedText,
      selectable: selectable,
      styleSheet: MarkdownStyleSheet(
        p: TextStyle(color: defaultColor, fontSize: defaultFontSize, height: 1.6, fontWeight: defaultFontWeight),
        h1: TextStyle(color: defaultColor, fontSize: defaultFontSize + 6, fontWeight: FontWeight.bold),
        h2: TextStyle(color: defaultColor, fontSize: defaultFontSize + 4, fontWeight: FontWeight.bold),
        h3: TextStyle(color: defaultColor, fontSize: defaultFontSize + 2, fontWeight: FontWeight.bold),
        listBullet: TextStyle(color: defaultColor, fontSize: defaultFontSize),
        strong: TextStyle(color: defaultColor, fontSize: defaultFontSize, fontWeight: FontWeight.bold),
        code: TextStyle(backgroundColor: const Color(0xFF1E293B), color: const Color(0xFF93C5FD), fontFamily: 'monospace', fontSize: defaultFontSize),
        codeblockDecoration: BoxDecoration(color: const Color(0xFF0F172A), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFF334155))),
        blockquoteDecoration: const BoxDecoration(color: Color(0xFF1E293B), borderRadius: BorderRadius.horizontal(right: Radius.circular(8)), border: Border(left: BorderSide(color: Color(0xFF3B82F6), width: 4))),
      ),
      builders: {
        'math_display': MathElementBuilder(defaultColor, defaultFontSize, MathStyle.display),
        'math_inline': MathElementBuilder(defaultColor, defaultFontSize, MathStyle.text),
      },
      extensionSet: md.ExtensionSet(
        md.ExtensionSet.gitHubFlavored.blockSyntaxes,[...md.ExtensionSet.gitHubFlavored.inlineSyntaxes, MathInlineSyntax()],
      ),
    );
  }
}

class MathInlineSyntax extends md.InlineSyntax {
  MathInlineSyntax() : super(r'(\$\$?)([\s\S]+?)\1');

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    final isDisplay = match[1] == r'$$';
    final mathContent = match[2];
    if (mathContent != null) {
      final element = md.Element.text(isDisplay ? 'math_display' : 'math_inline', mathContent.trim());
      parser.addNode(element);
      return true;
    }
    return false;
  }
}

class MathElementBuilder extends MarkdownElementBuilder {
  final Color textColor;
  final double fontSize;
  final MathStyle mathStyle;

  MathElementBuilder(this.textColor, this.fontSize, this.mathStyle);

  @override
  Widget visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Math.tex(
        element.textContent,
        mathStyle: mathStyle,
        textStyle: TextStyle(color: textColor, fontSize: fontSize),
        onErrorFallback: (err) => Text(element.textContent, style: const TextStyle(color: Colors.red)),
      ),
    );
  }
}