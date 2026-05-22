import 'package:connect_all_mobile/core/network/api_client.dart';
import 'package:connect_all_mobile/core/socket/socket_service.dart';
import 'package:connect_all_mobile/core/storage/storage_service.dart';
import 'package:connect_all_mobile/feature/auth/data/datasources/auth_remote_datasources.dart';
import 'package:connect_all_mobile/feature/auth/data/repository/auth_repository_impl.dart';
import 'package:connect_all_mobile/feature/auth/domain/repository/auth_repository.dart';
import 'package:connect_all_mobile/feature/auth/domain/usecases/get_cached_user_usecase.dart';
import 'package:connect_all_mobile/feature/auth/domain/usecases/login_usecase.dart';
import 'package:connect_all_mobile/feature/auth/domain/usecases/logout_usecases.dart';
import 'package:connect_all_mobile/feature/auth/domain/usecases/register_usecase.dart';
import 'package:connect_all_mobile/feature/auth/presentation/bloc/auth_bloc.dart';
import 'package:connect_all_mobile/feature/home/data/datasources/conversation_remote_datasources.dart';
import 'package:connect_all_mobile/feature/home/data/repository/conversation_repository_impl.dart';
import 'package:connect_all_mobile/feature/home/domain/repository/coversatation_repository.dart';
import 'package:connect_all_mobile/feature/home/domain/usecases/get_conversation_usecase.dart';
import 'package:connect_all_mobile/feature/home/domain/usecases/get_messages_usecase.dart';
import 'package:connect_all_mobile/feature/home/domain/usecases/send_message_usecase.dart';
import 'package:connect_all_mobile/feature/home/presentation/bloc/conversation_bloc.dart';
import 'package:connect_all_mobile/feature/home/presentation/bloc/message_bloc.dart';
import 'package:get_it/get_it.dart';

final sl = GetIt.instance; // sl = service locator

Future<void> setupDependencies() async {
  // ── Core ──────────────────────────────────────────────
  sl.registerLazySingleton<StorageService>(() => StorageService());

  sl.registerLazySingleton<ApiClient>(() => ApiClient(storageService: sl()));

  // ── SocketService ──────────────────────────────────────────────
  sl.registerLazySingleton<SocketService>(
    () => SocketService(storageService: sl()),
  );

  // ── Data ──────────────────────────────────────────────
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(apiClient: sl(), storageService: sl()),
  );

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl()),
  );

  // ── Domain ────────────────────────────────────────────
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => RegisterUseCase(sl()));
  sl.registerLazySingleton(() => GetCachedUserUsecase(sl()));
  sl.registerLazySingleton(() => LogoutUsecases(authRepository: sl()));

  // ── Presentation ──────────────────────────────────────
  sl.registerFactory(
    () => AuthBloc(
      loginUseCase: sl(),
      registerUseCase: sl(),
      getCachedUserUsecase: sl(),
      socketService: sl(), // 🆕
      logoutUsecases: sl(), // 🆕
    ),
  );

  // Data
  sl.registerLazySingleton<ConversationRemoteDatasources>(
    () => ConversationRemoteDatasourcesImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<ConversationRepository>(
    () => ConversationRepositoryImpl(remoteDataSource: sl()),
  );

  // UseCases
  sl.registerLazySingleton(() => GetConversationsUseCase(sl()));
  sl.registerLazySingleton(() => GetMessagesUseCase(sl()));
  sl.registerLazySingleton(() => SendMessageUseCase(sl()));

  // Blocs
  sl.registerFactory(
    () => ConversationBloc(
      getConversationsUseCase: sl(),
      conversationRepository: sl(),
    ),
  );
  sl.registerFactory(
    () => MessageBloc(
      getMessagesUseCase: sl(),
      sendMessageUseCase: sl(),
      socketService: sl(),
    ),
  );
}
