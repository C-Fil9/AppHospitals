import 'package:equatable/equatable.dart';

class Contact extends Equatable {
  final String? id;
  final String name;
  final String email;
  final String phone;
  final String subject;
  final String message;
  final String status;
  final DateTime createdAt;
  final DateTime? repliedAt;
  final String? replyMessage;

  const Contact({
    this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.subject,
    required this.message,
    this.status = 'pending',
    required this.createdAt,
    this.repliedAt,
    this.replyMessage,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        phone,
        subject,
        message,
        status,
        createdAt,
        repliedAt,
        replyMessage,
      ];
}
