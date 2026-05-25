import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/contact.dart';

abstract class ContactRepository {
  Future<Either<Failure, Contact>> submitContact(Contact contact);
  Future<Either<Failure, List<Contact>>> getContactsByUser(String email);
}
