import 'package:connect_all_mobile/core/socket/socket_service.dart';
import 'package:connect_all_mobile/core/storage/storage_service.dart';
import 'package:connect_all_mobile/feature/auth/domain/entities/user_entity.dart';
import 'package:connect_all_mobile/feature/auth/domain/usecases/get_cached_user_usecase.dart';
import 'package:connect_all_mobile/feature/auth/domain/usecases/login_usecase.dart';
import 'package:connect_all_mobile/feature/auth/domain/usecases/logout_usecases.dart';
import 'package:connect_all_mobile/feature/auth/domain/usecases/register_usecase.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final GetCachedUserUsecase getCachedUserUsecase;
  final SocketService socketService; // 🆕
  final LogoutUsecases logoutUsecases; // 🆕

  AuthBloc({
    required this.loginUseCase,
    required this.registerUseCase,
    required this.getCachedUserUsecase,
    required this.socketService, // 🆕
    required this.logoutUsecases, // 🆕
  }) : super(AuthInitial()) {
    on<AppStarted>(_onAppStarted);
    on<LoginRequested>(_onLoginRequested);
    on<RegisterRequested>(_onRegisterRequested);

    on<LogoutRequested>(_onLogoutRequested);
  }
  // Runs once on startup — checks if token exists
  Future<void> _onAppStarted(AppStarted event, Emitter<AuthState> emit) async {
    final token = await getCachedUserUsecase();
    if (token != null && token.isNotEmpty) {
      await socketService.connect(); // 🆕 reconnect on app restart

      emit(AuthAuthenticated(user: token));
    } else {
      emit(AuthInitial()); // no token → go to login
    }
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await loginUseCase(event.email, event.password);
    result.fold(
      (failure) => emit(AuthFailure(message: failure.message)),
      (user) => emit(AuthSuccess(user: user)),
    );
    if (state is AuthSuccess) {
      await socketService.connect();
    }
  }

  Future<void> _onRegisterRequested(
    RegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await registerUseCase(
      event.name,
      event.email,
      event.password,
    );
    // ✅ handle fold synchronously — no async inside
    result.fold(
      (failure) => emit(AuthFailure(message: failure.message)),
      (user) => emit(AuthSuccess(user: user)), // emit first
    );

    // ✅ connect AFTER fold completes — token is saved by now
    if (state is AuthSuccess) {
      await socketService.connect();
    }
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    socketService.disconnect(); // 🆕 disconnect from socket

    await logoutUsecases(); // 🆕 call the logout use case
    emit(AuthInitial());
  }
}
