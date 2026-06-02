import 'dart:convert';
import 'dart:typed_data';
import 'package:uuid/uuid.dart';
import '../../../../core/services/ilm_ai_gateway.dart';

class AiTestGeneratorDataSource {
  AiTestGeneratorDataSource();

  Future<Map<String, dynamic>> generateTest({
    required String subject,
    required String topic,
    required String type,
    required int count,
    required String mode,
    Uint8List? imageBytes,
  }) async {
    String modeInstruction = "";
    if (mode == "topic") {
      modeInstruction = "Faqat berilgan mavzu: '$topic' doirasida savollar tuz.";
    } else if (mode == "test_image") {
      modeInstruction =
          "Berilgan rasmda testlar mavjud. Shu testlarning strukturasi, qiyinlik darajasi va mantiqiga o'xshash, lekin mutlaqo yangi testlar tuz.";
    } else if (mode == "note_image") {
      modeInstruction =
          "Berilgan rasmda ma'ruza matni bor. Faqat shu matn ichidagi faktlar va ma'lumotlarga asoslanib testlar tuz.";
    }

    final prompt = """
Siz Dreamstudy koinot ta'lim tizimining yuqori malakali AI o'qituvchisisiz.
Quyidagi shartlar asosida $count ta test savolini yaratishingiz kerak:
Fan: $subject
Mavzu: $topic
Turi: $type fan
Rejim: $modeInstruction

Qat'iy qoidalar:
1. Barcha testlar ilmiy jihatdan to'g'ri, faktlarga asoslangan bo'lishi shart.
2. Hech qanday so'kinish yoki ta'limga zid so'zlar bo'lmasin.
3. Har bir savolda aynan 4 ta variant (A, B, C, D) bo'lishi shart.
4. Har bir savolning faqat bitta to'g'ri javobi bo'lishi shart.
5. Qaytarilgan javob FAQAAT VA FAQAAT yaroqli JSON formatida bo'lishi kerak. Markdown (```json) ishlatmang.
6. Barcha matematik, kimyoviy va fizik formulalar qat'iy LaTeX formatida bo'lishi shart. Inline formulalar uchun bitta dollar belgisi (\$ formula \$), alohida qator uchun ikkita dollar belgisi (\$\$ formula \$\$) ishlating.

JSON strukturasi qat'iy quyidagicha bo'lishi talab qilinadi:
{
  "title": "$topic bo'yicha testi",
  "category_id": "$subject",
  "topic_id": "$topic",
  "test_type": "$type",
  "description": "Dreamstudy AI tomonidan kashf etildi",
  "author": "Dreamstudy AI",
  "tests":[
    {
      "id": "tasodifiy_id",
      "question": "Savol matni (\$ formula \$)",
      "options":["Variant 1", "Variant 2", "Variant 3", "Variant 4"],
      "correct_index": 0,
      "explanation": "Nega aynan shu javob to'g'ri ekanligi haqida izoh",
      "time_limit_sec": 45
    }
  ]
}
""";

    try {
      final media = <GatewayMedia>[];
      if (imageBytes != null && (mode == "test_image" || mode == "note_image")) {
        media.add(GatewayMedia('image/jpeg', imageBytes));
      }

      String rawText = await IlmAiGateway.generate(
        prompt: prompt,
        model: 'flash',
        media: media,
        temperature: 0.4,
      );
      rawText = rawText.replaceAll('```json', '').replaceAll('```', '').trim();

      final Map<String, dynamic> jsonMap = json.decode(rawText);

      final uuid = const Uuid();
      if (jsonMap.containsKey('tests')) {
        for (var test in jsonMap['tests']) {
          test['id'] = uuid.v4();
        }
      }

      return jsonMap;
    } catch (e) {
      throw Exception("Yangi test yaratishda xatolik yuz berdi. Qaytadan urinib ko'ring.");
    }
  }
}
