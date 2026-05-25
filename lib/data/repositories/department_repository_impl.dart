import '../../domain/entities/department.dart';
import '../../domain/repositories/department_repository.dart';
import '../datasources/mongodb_datasource.dart';

class DepartmentRepositoryImpl implements DepartmentRepository {
  final MongoDbDatasource datasource;

  DepartmentRepositoryImpl({required this.datasource});

  @override
  Future<List<Department>> getDepartments() async {
    return await datasource.getDepartments();
  }
}
