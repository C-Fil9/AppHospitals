import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/contact.dart';
import '../repositories/contact_repository.dart';

class GetContactsByUserUseCase {
  final ContactRepository repository;

  GetContactsByUserUseCase({required this.repository});

  Future<Either<Failure, List<Contact>>> call(String email) {
    return repository.getContactsByUser(email);
  }
}
