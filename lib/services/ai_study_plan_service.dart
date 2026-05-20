import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../core/constants/app_constants.dart';

class StudyPlanDay {
  final int day;
  final String title;
  final List<StudyTask> tasks;
  final int estimatedMinutes;

  StudyPlanDay({
    required this.day,
    required this.title,
    required this.tasks,
    required this.estimatedMinutes,
  });
}

class StudyTask {
  final String type; // 'lesson', 'quiz', 'exercise', 'review'
  final String taskId;
  final String taskTitle;
  final String? courseName;
  final int? xpReward;

  StudyTask({
    required this.type,
    required this.taskId,
    required this.taskTitle,
    this.courseName,
    this.xpReward,
  });
}

class AIStudyPlanService {
  GenerativeModel? _model;

  AIStudyPlanService() {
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

  /// Generate a personalized study plan based on user's progress
  Future<List<StudyPlanDay>> generateStudyPlan({
    required String oderId,
    required String userName,
    int planDays = 7,
    int minutesPerDay = 60,
  }) async {
    if (_model == null) {
      throw Exception('Gemini API chưa được cấu hình.');
    }

    // Fetch user data
    final userDoc = await FirebaseFirestore.instance
        .collection(AppConstants.usersCollection)
        .doc(oderId)
        .get();

    final userData = userDoc.data() ?? {};

    // Fetch all courses
    final coursesSnapshot = await FirebaseFirestore.instance
        .collection(AppConstants.coursesCollection)
        .where('isPublished', isEqualTo: true)
        .get();

    final courses = coursesSnapshot.docs.map((doc) {
      final d = doc.data();
      return {
        'id': doc.id,
        'title': d['title'] ?? '',
        'description': d['description'] ?? '',
        'category': d['category'] ?? '',
        'totalLessons': d['totalLessons'] ?? 0,
      };
    }).toList();

    final coursesJson = courses.map((c) => '- ${c['title']} (${c['totalLessons']} bài)').join('\n');
    final completedCourses = List<String>.from(userData['completedCourses'] ?? []);
    final completedLessons = List<String>.from(userData['completedLessons'] ?? []);

    final prompt = '''
Bạn là chuyên gia tư vấn học tập. Tạo lộ trình học tập cá nhân hóa cho học viên "$userName".

THÔNG TIN HỌC VIÊN:
- Khóa học đã hoàn thành: ${completedCourses.isEmpty ? 'Chưa có' : completedCourses.join(', ')}
- Số bài đã học: ${completedLessons.length}
- Thời gian học mỗi ngày mong muốn: $minutesPerDay phút
- Số ngày trong kế hoạch: $planDays ngày

CÁC KHÓA HỌC KHẢ DỤNG:
$coursesJson

YÊU CẦU:
- Tạo lộ trình học chi tiết cho $planDays ngày
- Mỗi ngày có tối đa ~$minutesPerDay phút học
- Xen kẽ các hoạt động: học bài mới, ôn tập, làm quiz
- Ưu tiên khuyến khích học viên tiếp tục khóa đang học dở
- Đưa ra gợi ý nghỉ ngơi và duy trì streak
- Phù hợp với trình độ và tốc độ học của người mới

Trả lời CHÍNH XÁC theo format JSON sau (không có gì khác ngoài JSON):
{
  "planDays": [
    {
      "day": 1,
      "title": "Ngày 1: Bắt đầu hành trình",
      "estimatedMinutes": 60,
      "tasks": [
        {
          "type": "lesson",
          "taskId": "course_flutter_basic_lesson_0",
          "taskTitle": "Giới thiệu Flutter và Dart",
          "courseName": "Flutter Cơ Bản",
          "xpReward": 20
        },
        {
          "type": "exercise",
          "taskId": "ai_exercise_1",
          "taskTitle": "Bài tập ôn tập từ vựng và khái niệm",
          "courseName": "Flutter Cơ Bản",
          "xpReward": 15
        }
      ]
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
      final planDaysList = json['planDays'] as List;

      return planDaysList.map((day) {
        final d = day as Map<String, dynamic>;
        final tasksList = (d['tasks'] as List).map((t) {
          final task = t as Map<String, dynamic>;
          return StudyTask(
            type: task['type'] ?? 'lesson',
            taskId: task['taskId'] ?? '',
            taskTitle: task['taskTitle'] ?? '',
            courseName: task['courseName'],
            xpReward: task['xpReward'],
          );
        }).toList();

        return StudyPlanDay(
          day: d['day'] ?? 0,
          title: d['title'] ?? '',
          estimatedMinutes: d['estimatedMinutes'] ?? minutesPerDay,
          tasks: tasksList,
        );
      }).toList();
    } catch (e) {
      throw Exception('Không thể parse kết quả từ AI. Vui lòng thử lại.');
    }
  }

  /// Analyze user's learning progress and provide insights
  Future<String> analyzeProgress(String oderId) async {
    if (_model == null) {
      throw Exception('Gemini API chưa được cấu hình.');
    }

    final userDoc = await FirebaseFirestore.instance
        .collection(AppConstants.usersCollection)
        .doc(oderId)
        .get();

    if (!userDoc.exists) {
      throw Exception('Không tìm thấy thông tin người dùng.');
    }

    final userData = userDoc.data()!;
    final xp = userData['xp'] ?? 0;
    final level = userData['level'] ?? 1;
    final streak = userData['streak'] ?? 0;
    final completedCourses = List<String>.from(userData['completedCourses'] ?? []);
    final completedLessons = List<String>.from(userData['completedLessons'] ?? []);
    final courseProgress = List<Map<String, dynamic>>.from(userData['courseProgress'] ?? []);
    final quizHistory = List<Map<String, dynamic>>.from(userData['quizHistory'] ?? []);

    final prompt = '''
Phân tích tiến độ học tập của người dùng và đưa ra gợi ý:

THÔNG TIN NGƯỜI DÙNG:
- XP hiện tại: $xp
- Level: $level
- Streak (ngày học liên tục): $streak
- Số khóa học đã hoàn thành: ${completedCourses.length}
- Số bài học đã hoàn thành: ${completedLessons.length}
- Tiến độ khóa học đang học: ${courseProgress.map((p) => '${p['courseName']}: ${p['progressPercent']}%').join(', ')}
- Lịch sử quiz: ${quizHistory.isEmpty ? 'Chưa có quiz nào' : quizHistory.map((q) => '${q['lessonTitle']}: ${q['score']}/${q['totalQuestions']} điểm').join(', ')}

Trả lời bằng tiếng Việt, ngắn gọn, thân thiện:
1. Đánh giá tổng quan tiến độ học tập
2. Chỉ ra điểm mạnh
3. Gợi ý cải thiện
4. Đưa ra 2-3 mục tiêu cụ thể cho tuần tới

Viết dưới dạng text thường, không format JSON.
''';

    final response = await _model!.generateContent([Content.text(prompt)]);
    return response.text ?? 'Không thể phân tích tiến độ. Vui lòng thử lại.';
  }
}
