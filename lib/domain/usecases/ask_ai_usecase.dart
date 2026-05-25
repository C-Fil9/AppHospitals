import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/chat_message.dart';
import '../repositories/ai_repository.dart';

class AskAiUseCase {
  final AiRepository repository;

  AskAiUseCase({required this.repository});

  Future<Either<Failure, ChatMessage>> call(String message, List<ChatMessage> history) {
    return repository.sendMessage(message, history);
  }
}
