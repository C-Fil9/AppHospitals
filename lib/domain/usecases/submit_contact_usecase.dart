import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/contact.dart';
import '../repositories/contact_repository.dart';

class SubmitContactUseCase {
  final ContactRepository repository;

  SubmitContactUseCase({required this.repository});

  Future<Either<Failure, Contact>> call(Contact contact) {
    return repository.submitContact(contact);
  }
}
