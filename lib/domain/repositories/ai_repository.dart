import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/chat_message.dart';

abstract class AiRepository {
  /// Start or continue a chat with the AI
  /// Takes the user message, the current history, and returns the AI response
  Future<Either<Failure, ChatMessage>> sendMessage(
    String message,
    List<ChatMessage> history,
  );
}
