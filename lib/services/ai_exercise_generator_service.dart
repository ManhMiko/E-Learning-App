import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../core/constants/app_constants.dart';

class AIExercise {
  final String id;
  final String title;
  final String type; // 'fill_blank', 'match', 'reorder', 'explain'
  final String instruction;
  final Map<String, dynamic> data;
  final String explanation;

  AIExercise({
    required this.id,
    required this.title,
    required this.type,
    required this.instruction,
    required this.data,
    required this.explanation,
  });
}

class AIExerciseGeneratorService {
  GenerativeModel? _model;

  AIExerciseGeneratorService() {
    _initModel();
  }

  void _initModel() {
    final apiKey = AppConstants.geminiApiKey;
    if (apiKey.isNotEmpty) {
      _model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: apiKey,
      );
    }
  }

  bool get isConfigured => _model != null;

  /// Generate practice exercises from lesson content
  Future<List<AIExercise>> generateExercises({
    required String topic,
    required String lessonTitle,
    String? lessonContent,
    int exerciseCount = 4,
  }) async {
    if (_model == null) {
      throw Exception('Gemini API chưa được cấu hình.');
    }

    final contentContext = lessonContent != null
        ? 'Nội dung bài học:\n$lessonContent\n\n'
        : '';

    final prompt = '''
Bạn là một giáo viên giàu kinh nghiệm. Tạo bài tập thực hành bằng tiếng Việt cho bài "$lessonTitle" thuộc chủ đề "$topic".

$contentContext
Yêu cầu:
- Tạo đúng $exerciseCount bài tập thuộc các loại khác nhau
- Có thể gồm: điền từ, ghép cột, sắp xếp thứ tự, giải thích khái niệm
- Bài tập phải thực tế, giúp học viên ôn luyện kiến thức
- Cung cấp đáp án và giải thích

Trả lời CHÍNH XÁC theo format JSON sau (không có gì khác ngoài JSON):
{
  "exercises": [
    {
      "type": "fill_blank",
      "title": "Điền từ còn thiếu",
      "instruction": "Điền từ/thông tin còn thiếu vào chỗ trống:",
      "data": {
        "sentence": "Flutter là framework được phát triển bởi ___",
        "answer": "Google",
        "hint": "Công ty công nghệ lớn"
      },
      "explanation": "Flutter được phát triển bởi Google vào năm 2017."
    },
    {
      "type": "explain",
      "title": "Giải thích khái niệm",
      "instruction": "Giải thích ngắn gọn:",
      "data": {
        "question": "Widget là gì trong Flutter?",
        "sampleAnswer": "Widget là thành phần giao diện cơ bản nhất trong Flutter. Mọi thứ hiển thị trên màn hình đều là widget."
      },
      "explanation": "Widget là khối xây dựng cơ bản cho giao diện Flutter. Có hai loại: StatelessWidget (không trạng thái) và StatefulWidget (có trạng thái)."
    },
    {
      "type": "true_false",
      "title": "Đúng hay Sai",
      "instruction": "Cho biết các phát biểu sau Đúng hay Sai:",
      "data": {
        "items": [
          {"statement": "Flutter sử dụng ngôn ngữ Dart", "answer": true},
          {"statement": "Flutter chỉ có thể build ứng dụng iOS", "answer": false}
        ]
      },
      "explanation": "Flutter dùng Dart, và có thể build cross-platform (iOS, Android, Web, Desktop)."
    }
  ]
}
''';

    final response = await _model!.generateContent([Content.text(prompt)]);
    final text = response.text?.trim() ?? '';

    String jsonStr = text;
    if (text.contains('```json')) {
      jsonStr = text.split('```json').last.split('```').first;
    } else if (text.contains('```')) {
      jsonStr = text.split('```').last.split('```').first;
    }
    jsonStr = jsonStr.trim();

    try {
      final json = jsonDecode(jsonStr) as Map<String, dynamic>;
      final exercisesList = json['exercises'] as List;

      return exercisesList.asMap().entries.map((entry) {
        final e = entry.value as Map<String, dynamic>;
        return AIExercise(
          id: 'exercise_${DateTime.now().millisecondsSinceEpoch}_${entry.key}',
          title: e['title'] ?? '',
          type: e['type'] ?? 'explain',
          instruction: e['instruction'] ?? '',
          data: Map<String, dynamic>.from(e['data'] ?? {}),
          explanation: e['explanation'] ?? '',
        );
      }).toList();
    } catch (e) {
      throw Exception('Không thể parse kết quả từ AI. Vui lòng thử lại.');
    }
  }

  /// Generate exercises from a specific lesson in Firestore
  Future<List<AIExercise>> generateExercisesFromLesson(String lessonId) async {
    final lessonDoc = await FirebaseFirestore.instance
        .collection(AppConstants.lessonsCollection)
        .doc(lessonId)
        .get();

    if (!lessonDoc.exists) {
      throw Exception('Không tìm thấy bài học.');
    }

    final lessonData = lessonDoc.data()!;
    final lessonTitle = lessonData['title'] ?? '';
    final lessonDesc = lessonData['description'] ?? '';

    final courseId = lessonData['courseId'] ?? '';
    String courseTitle = 'Khóa học';
    if (courseId.isNotEmpty) {
      final courseDoc = await FirebaseFirestore.instance
          .collection(AppConstants.coursesCollection)
          .doc(courseId)
          .get();
      if (courseDoc.exists) {
        courseTitle = courseDoc.data()!['title'] ?? 'Khóa học';
      }
    }

    return generateExercises(
      topic: courseTitle,
      lessonTitle: lessonTitle,
      lessonContent: lessonDesc,
      exerciseCount: 4,
    );
  }
}
