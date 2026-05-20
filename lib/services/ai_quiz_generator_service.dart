import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../core/constants/app_constants.dart';
import '../features/quiz/models/quiz_model.dart';

class AIQuizGeneratorService {
  GenerativeModel? _model;

  AIQuizGeneratorService() {
    _initModel();
  }

  void _initModel() {
    final apiKey = AppConstants.geminiApiKey;
    if (apiKey.isNotEmpty) {
      _model = GenerativeModel(
        model: 'gemini-2.0-flash',
        apiKey: apiKey,
      );
    }
  }

  bool get isConfigured => _model != null;

  /// Generate a quiz for a specific course or topic
  Future<Quiz> generateQuiz({
    required String topic,
    required String courseTitle,
    int questionCount = 5,
    String? lessonContent,
  }) async {
    if (_model == null) {
      throw Exception('Gemini API chưa được cấu hình.');
    }

    final contentContext = lessonContent != null
        ? 'Nội dung bài học:\n$lessonContent\n\n'
        : '';

    final prompt = '''
Bạn là một chuyên gia giáo dục. Tạo một bài quiz trắc nghiệm bằng tiếng Việt về chủ đề "$topic" (khóa học: $courseTitle).

${contentContext}Yêu cầu:
- Tạo đúng $questionCount câu hỏi trắc nghiệm
- Mỗi câu hỏi có đúng 4 đáp án
- Các đáp án phải có độ dài tương đương nhau
- Chỉ có 1 đáp án đúng duy nhất
- Câu hỏi phải có tính thực tế, phân biệt được mức hiểu bài

Trả lời CHÍNH XÁC theo format JSON sau (không có gì khác ngoài JSON):
{
  "title": "Bài kiểm tra: $topic",
  "passingScore": 70,
  "xpReward": 30,
  "questions": [
    {
      "question": "Câu hỏi ở đây?",
      "options": ["Đáp án A", "Đáp án B", "Đáp án C", "Đáp án D"],
      "correctIndex": 0,
      "explanation": "Giải thích ngắn gọn tại sao đáp án này đúng."
    }
  ]
}
''';

    final response = await _model!.generateContent([Content.text(prompt)]);
    final text = response.text?.trim() ?? '';

    // Extract JSON from response
    String jsonStr = text;
    if (text.contains('```json')) {
      jsonStr = text.split('```json').last.split('```').first;
    } else if (text.contains('```')) {
      jsonStr = text.split('```').last.split('```').first;
    }
    jsonStr = jsonStr.trim();

    try {
      final json = jsonDecode(jsonStr) as Map<String, dynamic>;

      final questions = (json['questions'] as List).asMap().entries.map((entry) {
        final q = entry.value as Map<String, dynamic>;
        return QuizQuestion(
          question: q['question'] ?? '',
          options: List<String>.from(q['options'] ?? []),
          correctIndex: q['correctIndex'] ?? 0,
          explanation: q['explanation'],
        );
      }).toList();

      return Quiz(
        id: 'ai_quiz_${DateTime.now().millisecondsSinceEpoch}',
        lessonId: 'ai_generated',
        title: json['title'] ?? 'Bài kiểm tra: $topic',
        questions: questions,
        passingScore: json['passingScore'] ?? 70,
        xpReward: json['xpReward'] ?? 30,
        createdAt: DateTime.now(),
      );
    } catch (e) {
      throw Exception('Không thể parse kết quả từ AI. Vui lòng thử lại.');
    }
  }

  /// Generate a quiz from existing course lessons
  Future<Quiz> generateQuizFromCourse(String courseId) async {
    // Fetch course info
    final courseDoc = await FirebaseFirestore.instance
        .collection(AppConstants.coursesCollection)
        .doc(courseId)
        .get();

    if (!courseDoc.exists) {
      throw Exception('Không tìm thấy khóa học.');
    }

    final courseData = courseDoc.data()!;
    final courseTitle = courseData['title'] ?? 'Khóa học';

    // Fetch all lessons for this course
    final lessonsSnapshot = await FirebaseFirestore.instance
        .collection(AppConstants.lessonsCollection)
        .where('courseId', isEqualTo: courseId)
        .get();

    final lessonsContent = lessonsSnapshot.docs.map((doc) {
      final data = doc.data();
      return '- ${data['title']}: ${data['description']}';
    }).join('\n');

    if (lessonsContent.isEmpty) {
      throw Exception('Khóa học chưa có bài học nào.');
    }

    return generateQuiz(
      topic: 'Tổng hợp - $courseTitle',
      courseTitle: courseTitle,
      questionCount: 5,
      lessonContent: lessonsContent,
    );
  }
}
