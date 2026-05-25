import 'package:equatable/equatable.dart';
import '../../../../domain/entities/contact.dart';

abstract class ContactEvent extends Equatable {
  const ContactEvent();
  @override
  List<Object?> get props => [];
}

class SubmitContactEvent extends ContactEvent {
  final Contact contact;
  const SubmitContactEvent(this.contact);
  @override
  List<Object?> get props => [contact];
}

class FetchContactsEvent extends ContactEvent {
  final String email;
  const FetchContactsEvent(this.email);
  @override
  List<Object?> get props => [email];
}

abstract class ContactState extends Equatable {
  const ContactState();
  @override
  List<Object?> get props => [];
}

class ContactInitial extends ContactState {}
class ContactLoading extends ContactState {}
class ContactSuccess extends ContactState {
  final Contact? contact;
  final List<Contact>? history;
  const ContactSuccess({this.contact, this.history});
  @override
  List<Object?> get props => [contact, history];
}
class ContactError extends ContactState {
  final String message;
  const ContactError(this.message);
  @override
  List<Object?> get props => [message];
}
