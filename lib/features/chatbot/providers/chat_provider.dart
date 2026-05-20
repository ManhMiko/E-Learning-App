import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chat_message_model.dart';
import '../../../core/constants/app_constants.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final String? error;

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.error,
  });

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    String? error,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  GenerativeModel? _model;

  ChatNotifier() : super(const ChatState()) {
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

  void addWelcomeMessage() {
    if (state.messages.isEmpty) {
      state = state.copyWith(
        messages: [
          ChatMessage(
            id: 'welcome',
            role: 'assistant',
            content: 'Xin chào! Tôi là trợ lý học tập AI của bạn! Tôi có thể giúp bạn:\n\n'
                '📚 Giải thích khái niệm lập trình\n'
                '✏️ Hỗ trợ ôn tập bài học\n'
                '📝 Trả lời câu hỏi quiz\n'
                '💡 Gợi ý cách học hiệu quả\n\n'
                'Bạn đang muốn học về chủ đề gì hôm nay?',
            timestamp: DateTime.now(),
          ),
        ],
      );
    }
  }

  Future<void> sendMessage(String content, String oderId) async {
    if (content.trim().isEmpty) return;

    final userMsg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      role: 'user',
      content: content.trim(),
      timestamp: DateTime.now(),
    );
    state = state.copyWith(
      messages: [...state.messages, userMsg],
      isLoading: true,
      error: null,
    );

    if (_model == null) {
      final errorMsg = ChatMessage(
        id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
        role: 'assistant',
        content: 'AI Chat chưa được cấu hình. Vui lòng thêm Gemini API Key trong app_constants.dart.',
        timestamp: DateTime.now(),
      );
      state = state.copyWith(
        messages: [...state.messages, errorMsg],
        isLoading: false,
        error: 'Chưa cấu hình Gemini API Key',
      );
      return;
    }

    try {
      final context = state.messages
          .take(10)
          .map((m) => '${m.role}: ${m.content}')
          .join('\n');

      final prompt = '''Bạn là trợ lý học tập AI thông minh cho ứng dụng E-Learning. Vai trò của bạn là giúp người học hiểu bài, ôn tập, và trả lời câu hỏi về các chủ đề trong khóa học.

HƯỚNG DẪN:
1. TRẢ LỜI BẰNG TIẾNG VIỆT, thân thiện và nhiệt tình
2. GIẢI THÍCH CHI TIẾT: với các khái niệm khó, hãy chia thành các bước nhỏ, dễ hiểu
3. ĐƯA VÍ DỤ THỰC TẾ: minh họa bằng ví dụ code, ví dụ thực tế
4. NẾU CÂU HỎI KHÔNG RÕ: hỏi lại để hiểu rõ hơn
5. KHUYẾN KHÍCH HỌC TẬP: động viên người dùng khi họ đang gặp khó khăn

BẠN CÓ THỂ HỖ TRỢ:
- Giải thích khái niệm lập trình (Flutter, Dart, Firebase, v.v.)
- Trả lời câu hỏi quiz, kiểm tra kiến thức
- Hướng dẫn ôn tập và chuẩn bị thi
- Tạo câu hỏi thực hành
- Gợi ý lộ trình học

NỘI DUNG CUỘC HỘI THOẠI TRƯỚC:
$context

TIN NHẮN NGƯỜI DÙNG: $content

Hãy trả lời một cách hữu ích nhất:''';

      final response = await _model!.generateContent([Content.text(prompt)]);

      final assistantMsg = ChatMessage(
        id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
        role: 'assistant',
        content: response.text ?? 'Xin lỗi, tôi không thể trả lời lúc này.',
        timestamp: DateTime.now(),
      );

      state = state.copyWith(
        messages: [...state.messages, assistantMsg],
        isLoading: false,
      );

      if (oderId.isNotEmpty) {
        _saveToFirestore(oderId, content, response.text ?? '');
      }
    } catch (e) {
      final errorMsg = ChatMessage(
        id: (DateTime.now().millisecondsSinceEpoch + 2).toString(),
        role: 'assistant',
        content: 'Đã xảy ra lỗi: ${e.toString()}',
        timestamp: DateTime.now(),
      );
      state = state.copyWith(
        messages: [...state.messages, errorMsg],
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> _saveToFirestore(String oderId, String userContent, String aiContent) async {
    try {
      final batch = FirebaseFirestore.instance.batch();
      final userRef = FirebaseFirestore.instance
          .collection(AppConstants.chatHistoryCollection)
          .doc(oderId)
          .collection('messages')
          .doc();
      batch.set(userRef, {
        'role': 'user',
        'content': userContent,
        'timestamp': FieldValue.serverTimestamp(),
      });
      final aiRef = FirebaseFirestore.instance
          .collection(AppConstants.chatHistoryCollection)
          .doc(oderId)
          .collection('messages')
          .doc();
      batch.set(aiRef, {
        'role': 'assistant',
        'content': aiContent,
        'timestamp': FieldValue.serverTimestamp(),
      });
      await batch.commit();
    } catch (_) {}
  }

  void clearMessages() {
    state = const ChatState();
  }
}

final chatMessagesProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier();
});
