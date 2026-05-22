import 'package:connect_all_mobile/feature/auth/domain/repository/auth_repository.dart';

class LogoutUsecases {
  final AuthRepository authRepository;

  LogoutUsecases({required this.authRepository});

  Future<void> call() async {
    await authRepository.logout();
  }
}
