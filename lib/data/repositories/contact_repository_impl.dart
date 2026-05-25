import 'package:dartz/dartz.dart';
import '../../core/error/exceptions.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/contact.dart';
import '../../domain/repositories/contact_repository.dart';
import '../datasources/mongodb_datasource.dart';
import '../models/contact_model.dart';

class ContactRepositoryImpl implements ContactRepository {
  final MongoDbDatasource datasource;

  ContactRepositoryImpl({required this.datasource});

  @override
  Future<Either<Failure, Contact>> submitContact(Contact contact) async {
    try {
      final model = ContactModel.fromEntity(contact);
      final result = await datasource.createContact(model.toJson());
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Contact>>> getContactsByUser(String email) async {
    try {
      final results = await datasource.getContactsByEmail(email);
      return Right(results);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
