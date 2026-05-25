import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/submit_contact_usecase.dart';
import '../../../domain/usecases/get_contacts_by_user_usecase.dart';
import 'contact_state.dart';

class ContactBloc extends Bloc<ContactEvent, ContactState> {
  final SubmitContactUseCase submitContactUseCase;
  final GetContactsByUserUseCase getContactsByUserUseCase;

  ContactBloc({
    required this.submitContactUseCase,
    required this.getContactsByUserUseCase,
  }) : super(ContactInitial()) {
    on<SubmitContactEvent>(_onSubmitContact);
    on<FetchContactsEvent>(_onFetchContacts);
  }

  Future<void> _onSubmitContact(
    SubmitContactEvent event,
    Emitter<ContactState> emit,
  ) async {
    emit(ContactLoading());
    final result = await submitContactUseCase(event.contact);
    result.fold(
      (failure) => emit(ContactError(failure.message)),
      (contact) => emit(ContactSuccess(contact: contact)),
    );
  }

  Future<void> _onFetchContacts(
    FetchContactsEvent event,
    Emitter<ContactState> emit,
  ) async {
    emit(ContactLoading());
    final result = await getContactsByUserUseCase(event.email);
    result.fold(
      (failure) => emit(ContactError(failure.message)),
      (history) => emit(ContactSuccess(history: history)),
    );
  }
}
