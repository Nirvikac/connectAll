import 'package:connect_all_mobile/core/error/failure.dart';
import 'package:connect_all_mobile/feature/auth/domain/entities/user_entity.dart';
import 'package:connect_all_mobile/feature/auth/domain/repository/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

 

class LoginUseCase {
  final AuthRepository repository;
  LoginUseCase(this.repository);

  Future<Either<Failure, User>> call(String email, String password) {
    return repository.login(email, password);
  }
}