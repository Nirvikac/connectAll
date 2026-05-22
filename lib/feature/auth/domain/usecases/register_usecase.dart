import 'package:connect_all_mobile/core/error/failure.dart';
import 'package:connect_all_mobile/feature/auth/domain/entities/user_entity.dart';
import 'package:connect_all_mobile/feature/auth/domain/repository/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

class RegisterUseCase {
  final AuthRepository repository;
  RegisterUseCase(this.repository);

  Future<Either<Failure, User>> call(
    String name,
    String email,
    String password,
  ) {
    return repository.register(name, email, password);
  }
}