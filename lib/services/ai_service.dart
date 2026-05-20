import 'package:google_generative_ai/google_generative_ai.dart';
import '../core/constants/app_constants.dart';

class AIService {
  GenerativeModel? _model;

  AIService() {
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

  GenerativeModel? get model => _model;
  bool get isConfigured => _model != null;

  Future<String> generateContent(String prompt) async {
    if (_model == null) {
      throw Exception('Gemini API chưa được cấu hình. Vui lòng thêm API key.');
    }
    final response = await _model!.generateContent([Content.text(prompt)]);
    return response.text ?? '';
  }
}
