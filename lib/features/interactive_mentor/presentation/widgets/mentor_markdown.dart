import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:markdown/markdown.dart' as md;


class MentorMarkdown extends StatelessWidget {
  final String text;
  const MentorMarkdown({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    // Markdown matnini tekshirib, $$ va $ belgilarni to'g'irlash uchun maxsus parser yasash biroz murakkab,
    // Shuning uchun eng zo'r usul: flutter_markdown paketining 'builders' xususiyatidan foydalanamiz.
    // Ammo hozircha, eng barqaror ishlashi uchun, matnni parchalab o'qiymiz.

    return MarkdownBody(
      data: text,
      selectable: true,
      styleSheet: MarkdownStyleSheet(
        p: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 15, height: 1.6),
        h1: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        h2: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        h3: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        listBullet: const TextStyle(color: Color(0xFF38BDF8)),
        code: const TextStyle(backgroundColor: Color(0xFF1E293B), color: Color(0xFF93C5FD), fontFamily: 'monospace'),
        codeblockDecoration: BoxDecoration(color: const Color(0xFF0F172A), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFF334155))),
        blockquoteDecoration: BoxDecoration(color: const Color(0xFF1E293B), borderRadius: const BorderRadius.horizontal(right: Radius.circular(8)), border: const Border(left: BorderSide(color: Color(0xFF3B82F6), width: 4))),
      ),
      builders: {
        'math': MathElementBuilder(), // $...$ va $$...$$ uchun
      },
      extensionSet: md.ExtensionSet(
        md.ExtensionSet.gitHubFlavored.blockSyntaxes,
        [...md.ExtensionSet.gitHubFlavored.inlineSyntaxes, MathInlineSyntax()],
      ),
    );
  }
}

// LaTeX ni ushlash uchun maxsus Markdown qoidalari

class MathInlineSyntax extends md.InlineSyntax {
  MathInlineSyntax() : super(r'\$\$(.+?)\$\$|\$(.+?)\$');

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    final mathContent = match[1] ?? match[2];
    if (mathContent != null) {
      final element = md.Element.text('math', mathContent);
      parser.addNode(element);
      return true;
    }
    return false;
  }
}

class MathElementBuilder extends MarkdownElementBuilder {
  @override
  Widget visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    return Math.tex(
      element.textContent,
      mathStyle: MathStyle.display,
      textStyle: const TextStyle(color: Colors.white, fontSize: 16),
      onErrorFallback: (err) => Text(element.textContent, style: const TextStyle(color: Colors.red)),
    );
  }
}