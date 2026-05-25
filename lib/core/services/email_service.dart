import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

class EmailService {
  static final EmailService _instance = EmailService._internal();

  factory EmailService() {
    return _instance;
  }

  EmailService._internal();

  /// Sends an email using the configuration from .env
  Future<bool> sendEmail({
    required String toEmail,
    required String subject,
    required String textBody,
    String? htmlBody,
  }) async {
    final username = dotenv.env['EMAIL_USER'];
    final password = dotenv.env['EMAIL_PASS'];

    if (username == null || password == null) {
      throw Exception('Email credentials are not set in the .env file.');
    }

    // Configure the SMTP server for Gmail
    final smtpServer = gmail(username, password);

    // Create the message
    final message = Message()
      ..from = Address(username, 'CFil Clinic System')
      ..recipients.add(toEmail)
      ..subject = subject
      ..text = textBody;

    if (htmlBody != null) {
      message.html = htmlBody;
    }

    try {
      final sendReport = await send(message, smtpServer);
      print('Message sent: ' + sendReport.toString());
      return true;
    } on MailerException catch (e) {
      print('Message not sent. \n${e.message}');
      for (var p in e.problems) {
        print('Problem: ${p.code}: ${p.msg}');
      }
      return false;
    } catch (e) {
      print('Unexpected error sending email: $e');
      return false;
    }
  }

  /// Helper method to send a simple appointment confirmation email
  Future<void> sendAppointmentConfirmation({
    required String patientName,
    required String toEmail,
    required String doctorName,
    required DateTime dateTime,
  }) async {
    final subject = 'Appointment Confirmation with $doctorName';

    final htmlBody = '''
      <h2>Appointment Confirmed!</h2>
      <p>Dear $patientName,</p>
      <p>Your appointment with <strong>$doctorName</strong> has been successfully booked.</p>
      <p><strong>Date & Time:</strong> ${dateTime.toString()}</p>
      <p>Thank you for choosing CFil Clinic.</p>
    ''';

    final textBody =
        'Dear $patientName,\n\nYour appointment with $doctorName has been successfully booked on ${dateTime.toString()}.\n\nThank you for choosing CFil Clinic.';

    await sendEmail(
      toEmail: toEmail,
      subject: subject,
      textBody: textBody,
      htmlBody: htmlBody,
    );
  }

  /// Helper method to send a registration confirmation email
  Future<void> sendRegistrationConfirmation({
    required String userName,
    required String toEmail,
  }) async {
    final subject = 'Welcome to CFil Clinic System';

    final htmlBody = '''
      <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px; border: 1px solid #e0e0e0; border-radius: 10px;">
        <h2 style="color: #00796b;">Welcome to CFil Clinic!</h2>
        <p>Dear <strong>$userName</strong>,</p>
        <p>Thank you for registering with the CFil Clinic Management System. Your account has been successfully created.</p>
        <p>You can now log in to book appointments and view your medical records.</p>
        <div style="background-color: #f5f5f5; padding: 15px; border-radius: 5px; margin: 20px 0;">
          <p style="margin: 0; color: #555;"><strong>Login Email:</strong> $toEmail</p>
        </div>
        <p>If you have any questions, please contact our support team.</p>
        <p>Best regards,<br>The CFil Clinic Team</p>
      </div>
    ''';

    final textBody =
        'Dear $userName,\n\nWelcome to CFil Clinic! Your account ($toEmail) has been successfully registered.\n\nThank you for joining us.\n\nBest regards,\nThe CFil Clinic Team';

    await sendEmail(
      toEmail: toEmail,
      subject: subject,
      textBody: textBody,
      htmlBody: htmlBody,
    );
  }
}
