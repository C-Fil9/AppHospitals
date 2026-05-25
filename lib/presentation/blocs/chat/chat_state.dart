import 'package:equatable/equatable.dart';
import '../../../../domain/entities/chat_message.dart';

abstract class ChatState extends Equatable {
  final List<ChatMessage> messages;

  const ChatState({required this.messages});

  @override
  List<Object?> get props => [messages];
}

class ChatInitial extends ChatState {
  const ChatInitial({super.messages = const []});
}

class ChatThinking extends ChatState {
  const ChatThinking({required super.messages});
}

class ChatSuccess extends ChatState {
  const ChatSuccess({required super.messages});
}

class ChatError extends ChatState {
  final String error;

  const ChatError({required super.messages, required this.error});

  @override
  List<Object?> get props => [messages, error];
}
