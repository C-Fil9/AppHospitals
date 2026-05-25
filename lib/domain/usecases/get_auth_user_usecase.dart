import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class GetAuthUserUseCase {
  final AuthRepository repository;

  GetAuthUserUseCase(this.repository);

  Future<Either<Failure, User?>> call() async {
    return await repository.getAuthenticatedUser();
  }
}
