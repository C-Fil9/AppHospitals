import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/entities/chat_message.dart';
import '../../../../domain/usecases/ask_ai_usecase.dart';
import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final AskAiUseCase askAiUseCase;

  ChatBloc({required this.askAiUseCase}) : super(const ChatInitial()) {
    on<SendMessageEvent>(_onSendMessage);
    on<ClearChatEvent>(_onClearChat);
  }

  Future<void> _onSendMessage(
    SendMessageEvent event,
    Emitter<ChatState> emit,
  ) async {
    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: event.text,
      isUser: true,
      timestamp: DateTime.now(),
    );

    // Current history includes the new user message
    final currentMessages = List<ChatMessage>.from(state.messages)..add(userMessage);

    // Emit thinking state so UI shows typing indicator
    emit(ChatThinking(messages: currentMessages));

    // Call AI Use Case. We don't send the newly added userMessage in history 
    // because the instruction expects history EXCLUDING the current message.
    // Actually, `startChat(history)` usually takes previous history, and `sendMessage(text)` takes the new one.
    final historyForApi = state.messages; // Just previous messages
    
    final result = await askAiUseCase(event.text, historyForApi);

    result.fold(
      (failure) {
        emit(ChatError(messages: currentMessages, error: failure.message));
      },
      (aiMessage) {
        final updatedMessages = List<ChatMessage>.from(currentMessages)..add(aiMessage);
        emit(ChatSuccess(messages: updatedMessages));
      },
    );
  }

  void _onClearChat(ClearChatEvent event, Emitter<ChatState> emit) {
    emit(const ChatInitial(messages: []));
  }
}
