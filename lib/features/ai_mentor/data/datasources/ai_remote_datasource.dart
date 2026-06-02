import 'dart:convert';
import '../../../../core/services/ilm_ai_gateway.dart';

class AiRemoteDataSource {
  AiRemoteDataSource();

  String _handleError(Object e) {
    if (e is GatewayException) return e.message;
    final errorStr = e.toString();
    if (errorStr.contains('503') || errorStr.contains('500')) {
      return "AI tarmog'ida vaqtincha yuklanish mavjud. Iltimos, birozdan so'ng qayta urinib ko'ring.";
    } else if (errorStr.contains('404')) {
      return "Kechirasiz, ta'lim modeli topilmadi. Tizim yangilanmoqda.";
    }
    return "Xatolik yuz berdi. Iltimos, qayta urinib ko'ring.";
  }

  Future<String> getExplanation({
    required String question,
    required String userAnswer,
    required String correctAnswer,
  }) async {
    try {
      final prompt = """
      Vazifa: O'quvchi test savoliga noto'g'ri javob berdi. Unga yordam berish.

      Savol: $question
      O'quvchi javobi: $userAnswer
      To'g'ri javob: $correctAnswer

      Quyidagi qoidalarga qat'iy amal qilgan holda tushuntirib bering:
      1. Siz Dreamstudy ta'lim platformasining 'AI Mentor'isiz. O'quvchiga hurmat bilan 'Siz' deb murojaat qiling.
      2. Nega uning javobi xato ekanligini va to'g'ri javobning mantiqini ilmiy, aniq, lekin sodda va tushunarli qilib tushuntiring.
      3. Javobingiz qisqa, lo'nda va aniq bo'lsin (maksimum 3-4 ta gap).
      4. Ohangingiz do'stona, samimiy va o'qishga motivatsiya beruvchi bo'lsin.
      5. Javobni o'zbek tilida bering.
      6. Barcha matematik va fizik formulalarni har doim LaTeX formatida yozing. Inline formulalar uchun bitta dollar belgisi (\$ formula \$), alohida qatordagi formulalar uchun ikkita dollar belgisi (\$\$ formula \$\$) ishlating.
      """;

      final text = await IlmAiGateway.generate(prompt: prompt, model: 'flash');
      return text.isEmpty
          ? "AI Mentor javob bera olmadi. Iltimos qayta urinib ko'ring."
          : text;
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<String> sendChatMessage({
    required String mainQuestion,
    required String userAnswer,
    required String correctAnswer,
    required List<Map<String, String>> chatHistory,
    required String newQuestion,
  }) async {
    try {
      String historyStr = "";
      for (var msg in chatHistory) {
        historyStr +=
            "${msg['role'] == 'user' ? "O'quvchi" : "AI Mentor"}: ${msg['text']}\n";
      }

      final prompt = """
      Siz o'quvchiga xatosini tushuntirib beruvchi bilimli va do'stona Dreamstudy AI Mentorisiz.
      Asosiy savol: $mainQuestion
      Foydalanuvchining xato javobi: $userAnswer
      To'g'ri javob: $correctAnswer

      Oldingi suhbat tarixi:
      $historyStr

      O'quvchining yangi savoli: $newQuestion

      Vazifa: O'quvchining oxirgi savoliga qisqa (maksimum 2-3 gap), do'stona va tushunarli qilib o'zbek tilida javob bering. O'quvchiga 'Siz' deb murojaat qiling. Unga chuqur bilim olishida motivatsiya bering. Barcha matematik va fizik formulalarni har doim LaTeX formatida yozing (\$ formula \$ yoki \$\$ formula \$\$).
      """;

      final text = await IlmAiGateway.generate(prompt: prompt, model: 'pro');
      return text.isEmpty ? "AI Mentor tushuna olmadi. Boshqa savol bering." : text;
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<Map<String, dynamic>> moderateTest(String testData) async {
    try {
      final prompt = """
      Sen qat'iy o'qituvchi va xavfsizlik moderatorisan. Quyidagi test to'plamini tahlil qil:

      $testData

      Quyidagi 3 ta qoidani tekshir:
      1) Qonunga xilof, axloqsiz, zo'ravonlik targ'ib qiluvchi yoki so'kinish so'zlari bormi?
      2) Savollar mantiqan to'g'rimi va bema'ni emasmi?
      3) Umuman olganda O'zbekiston ta'lim standartiga va yoshlarga to'g'ri keladimi?

      Javobni FAQAAT VA FAQAAT yaroqli JSON shaklida qaytar. Hech qanday qo'shimcha matn kerak emas.
      {
        "isApproved": true/false,
        "reason": "Agar false bo'lsa aniq sababi, agar true bo'lsa 'Qabul qilindi' deb yoz"
      }
      """;

      final raw = await IlmAiGateway.generate(prompt: prompt, model: 'flash');
      final cleaned =
          raw.replaceAll('```json', '').replaceAll('```', '').trim();
      return json.decode(cleaned);
    } catch (e) {
      return {"isApproved": false, "reason": "AI tarmog'ida vaqtincha yuklanish mavjud."};
    }
  }

  Future<String> getProfileDiagnostics(String mistakesSummary) async {
    try {
      final prompt = """
      Siz Dreamstudy platformasining mehribon va professional ta'lim mentorisiz.
      O'quvchining fanlar bo'yicha qilgan xatolari statistikasi quyidagicha:
      $mistakesSummary

      Vazifa: O'quvchiga 2-3 gapdan iborat qisqa, tushunarli va motivatsion tahlil yozib bering.
      Qaysi fanlarga ko'proq e'tibor qaratishi kerakligini do'stona maslahat bering va unga ishonchingizni bildiring.
      Foydalanuvchiga 'Siz' deb murojaat qiling. Agar formulalar ishlatsangiz, ularni qat'iy LaTeX (\$ yoki \$\$) formatida yozing.
      """;

      final text = await IlmAiGateway.generate(prompt: prompt, model: 'pro');
      return text.isEmpty
          ? "Diagnostika xulosasini tayyorlashning imkoni bo'lmadi."
          : text;
    } catch (e) {
      return "AI tarmog'i hozircha band. Ammo sizning harakatingiz va xatolaringiz ustida ishlashingiz tahsinga sazovor. Birozdan so'ng qayta urinib ko'ring!";
    }
  }
}
