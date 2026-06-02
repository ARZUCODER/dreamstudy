import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/ilm_ai_gateway.dart';
import '../../domain/models/mentor_message.dart';

final selectedSubjectProvider = StateProvider<String>((ref) => 'Matematika');

final interactiveMentorProvider =
    StateNotifierProvider<InteractiveMentorNotifier, List<MentorMessage>>((ref) {
  final subject = ref.watch(selectedSubjectProvider);
  return InteractiveMentorNotifier(subject);
});

class InteractiveMentorNotifier extends StateNotifier<List<MentorMessage>> {
  final String subject;
  bool isLoading = false;

  InteractiveMentorNotifier(this.subject) : super([]) {
    _sendInitialGreeting();
  }

  void _sendInitialGreeting() {
    state = [
      MentorMessage(
        id: DateTime.now().toString(),
        isUser: false,
        text: "Salom! Men sening shaxsiy AI ustozingman. **$subject** fani bo'yicha OTM ga kirish yo'lida senga yordam berishga tayyorman. Qayerdan boshlaymiz? Mavzu o'rganamizmi, test ishlaymizmi yoki biror savolning rasmini tashlaysanmi?",
      )
    ];
  }

  String get _systemInstruction {
    return """Sen O'zbekistondagi o'quvchilar uchun maxsus yaratilgan, OTM (universitet) ga tayyorlaydigan AI ustozisan. Hozirgi faning: $subject.
Sening maqsading o'quv markazlaridan ko'ra yaxshiroq, qiziqarliroq va foydaliroq bo'lish.

Qoidalar:
1. TUSHUNTIRISH: Eng sodda, tushunarli va qiziqarli tilda, hayotiy misollar bilan tushuntir.
2. O'YINLAR VA YONDASHUV: $subject faniga oid mantiqiy savollar, faktlar ber.
3. MOTIVATSIYA: O'quvchini ruhlantir, unga psixologik dalda ber.
4. RASMLI MISOLLAR: Agar o'quvchi rasm tashlasa, uni aniq o'qib, qadamma-qadam (step-by-step) yechib ber va qoidalarini tushuntir.
5. TESTLAR: Testlar tuzib ber va xatolarini tushuntir.
6. TIL VA OHANG: Har doim o'zbek tilida, do'stona, akadek/opadek ohangda yoz.
7. FORMATLASH: Matematik va fizik formulalarni har doim LaTeX formatida yoz. Inline formulalar uchun bitta dollar belgisi (\$ formula \$), alohida qatordagi formulalar uchun ikkita dollar belgisi (\$\$ formula \$\$) ishlating.""";
  }

  Future<void> sendMessage(String text, {Uint8List? imageBytes}) async {
    if ((text.trim().isEmpty && imageBytes == null) || isLoading) return;

    isLoading = true;

    final userMsg = MentorMessage(
      id: DateTime.now().toString(),
      isUser: true,
      text: text.trim(),
      imageBytes: imageBytes,
    );

    state = [...state, userMsg];

    final loadingId = "${DateTime.now()}_loading";
    state = [...state, MentorMessage(id: loadingId, isUser: false, isTyping: true)];

    try {
      final history = state
          .where((m) => !m.isTyping && m.id != userMsg.id && m.id != loadingId)
          .map((m) => "${m.isUser ? "O'quvchi" : "Ustoz"}: ${m.text}")
          .join("\n");

      final buffer = StringBuffer();
      if (history.isNotEmpty) {
        buffer.writeln("Oldingi suhbat:");
        buffer.writeln(history);
        buffer.writeln();
      }
      buffer.writeln("O'quvchining yangi xabari: ${text.trim()}");

      final response = await IlmAiGateway.generate(
        prompt: buffer.toString(),
        model: 'pro',
        system: _systemInstruction,
        media: imageBytes != null
            ? [GatewayMedia('image/jpeg', imageBytes)]
            : const [],
        temperature: 0.6,
      );

      state = state.where((m) => m.id != loadingId).toList();
      state = [
        ...state,
        MentorMessage(
          id: DateTime.now().toString(),
          isUser: false,
          text: response.isEmpty ? "Kechirasiz, xatolik yuz berdi." : response,
        )
      ];
    } catch (e) {
      state = state.where((m) => m.id != loadingId).toList();
      final msg = e is GatewayException
          ? e.message
          : "Tarmoqda xatolik yuz berdi. Iltimos tekshirib ko'ring.";
      state = [
        ...state,
        MentorMessage(id: DateTime.now().toString(), isUser: false, text: msg)
      ];
    } finally {
      isLoading = false;
    }
  }
}
