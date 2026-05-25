import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart'
    hide ServerException;
import '../../domain/entities/chat_message.dart';
import '../../core/error/exceptions.dart';

class GeminiDatasource {
  Future<String> sendMessage(String text, List<ChatMessage> history) async {
    try {
      final apiKey = dotenv.env['GEMINI_API_KEY'];
      if (apiKey == null || apiKey.isEmpty) {
        throw ServerException(
          message: 'Gemini API Key chưa được cài đặt trong hệ thống',
        );
      }

      final promptInstruction =
          "Bạn là trợ lý y khoa ảo của hệ thống khám chữa bệnh CFil Hospital. "
          "Nhiệm vụ của bạn là tư vấn thân thiện, chuyên nghiệp, hỗ trợ bệnh nhân tìm thông tin về bác sĩ, "
          "triệu chứng bệnh lý, và hướng dẫn họ cách đặt lịch khám (ví dụ: 'Để đặt lịch khám, vui lòng chọn menu Trang Chủ -> Tìm Bác Sĩ'). "
          "Lưu ý: Bạn không được phép cung cấp phác đồ điều trị vì bạn không phải là bác sĩ thực thụ. "
          "Vui lòng trả lời ngắn gọn, có cấu trúc dễ đọc, dùng Markdown (danh sách bullet, in đậm) để tạo UI đẹp rành mạch.";

      final model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: apiKey,
        systemInstruction: Content.system(promptInstruction),
      );

      // Chuyển lịch sử trò chuyện sang định dạng của Generative AI
      final chatHistory =
          history.map((e) {
            final role = e.isUser ? 'user' : 'model';
            return Content(role, [TextPart(e.text)]);
          }).toList();

      final chatSession = model.startChat(history: chatHistory);
      final response = await chatSession.sendMessage(Content.text(text));

      if (response.text == null) {
        throw ServerException(message: 'AI không thể phản hồi lúc này');
      }

      return response.text!;
    } catch (e) {
      throw ServerException(message: 'Lỗi khi gọi AI: $e');
    }
  }
}
