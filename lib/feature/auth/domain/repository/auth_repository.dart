 import 'package:connect_all_mobile/core/error/failure.dart';
import 'package:connect_all_mobile/feature/auth/domain/entities/user_entity.dart';
import 'package:fpdart/fpdart.dart';
 
abstract class AuthRepository {
  Future<Either<Failure, User>> login(String email, String password);
  Future<Either<Failure, User>> register(String name, String email, String password);
  Future<Either<Failure, void>> logout();
}