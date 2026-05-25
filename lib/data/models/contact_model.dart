import 'package:mongo_dart/mongo_dart.dart' show ObjectId;
import '../../domain/entities/contact.dart';

class ContactModel extends Contact {
  const ContactModel({
    super.id,
    required super.name,
    required super.email,
    required super.phone,
    required super.subject,
    required super.message,
    super.status,
    required super.createdAt,
    super.repliedAt,
    super.replyMessage,
  });

  static String _extractId(dynamic idVal) {
    if (idVal is ObjectId) return idVal.toHexString();
    return idVal?.toString() ?? '';
  }

  factory ContactModel.fromJson(Map<String, dynamic> json) {
    DateTime parsedCreatedAt;
    if (json['createdAt'] != null) {
      if (json['createdAt'] is DateTime) {
        parsedCreatedAt = json['createdAt'] as DateTime;
      } else {
        parsedCreatedAt = DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now();
      }
    } else {
      parsedCreatedAt = DateTime.now();
    }

    DateTime? parsedRepliedAt;
    if (json['repliedAt'] != null) {
      if (json['repliedAt'] is DateTime) {
        parsedRepliedAt = json['repliedAt'] as DateTime;
      } else {
        parsedRepliedAt = DateTime.tryParse(json['repliedAt'].toString());
      }
    }

    return ContactModel(
      id: _extractId(json['_id']) != '' ? _extractId(json['_id']) : _extractId(json['id']),
      name: json['name'] as String? ?? json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      message: json['message'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      createdAt: parsedCreatedAt,
      repliedAt: parsedRepliedAt,
      replyMessage: json['replyMessage'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'subject': subject,
      'message': message,
      'status': status,
      'createdAt': createdAt,
      '__v': 0,
      if (repliedAt != null) 'repliedAt': repliedAt,
      if (replyMessage != null) 'replyMessage': replyMessage,
    };
  }

  factory ContactModel.fromEntity(Contact contact) {
    return ContactModel(
      id: contact.id,
      name: contact.name,
      email: contact.email,
      phone: contact.phone,
      subject: contact.subject,
      message: contact.message,
      status: contact.status,
      createdAt: contact.createdAt,
      repliedAt: contact.repliedAt,
      replyMessage: contact.replyMessage,
    );
  }
}
