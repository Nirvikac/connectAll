import 'package:connect_all_mobile/core/error/failure.dart';
import 'package:connect_all_mobile/core/network/api_client.dart';
import 'package:connect_all_mobile/core/storage/storage_service.dart';
import 'package:connect_all_mobile/feature/auth/data/models/user_model.dart';
import 'package:dio/dio.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login(String email, String password);
  Future<UserModel> register(String name, String email, String password);
  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;
  final StorageService storageService;

  AuthRemoteDataSourceImpl({
    required this.apiClient,
    required this.storageService,
  });

  @override
  Future<UserModel> login(String email, String password) async {
    try {
      final response = await apiClient.dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );

      final data = Map<String, dynamic>.from(response.data as Map);
      final rawUser = data['user'];
      final userJson = rawUser is Map
          ? Map<String, dynamic>.from(rawUser)
          : null;
      final token = (data['token'] ?? userJson?['token'])?.toString();

      if (userJson == null || token == null || token.isEmpty) {
        throw const Failure(message: 'Invalid response from server');
      }

      // Save token — interceptor will attach it to all future requests
      await storageService.write('jwt', token);
      // Return user with token included for easier access in the app
      print('✅ Login successful, token saved: $token'); // 🆕
      return UserModel.fromJson({...userJson, 'token': token});
    } on DioException catch (e) {
      final message = e.response?.data?['message'] ?? 'Login failed';
      throw Failure(message: message.toString());
    } on Failure {
      rethrow;
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  @override
  Future<UserModel> register(String name, String email, String password) async {
    try {
      final response = await apiClient.dio.post(
        '/auth/register',
        data: {'name': name, 'email': email, 'password': password},
      );

      final data = Map<String, dynamic>.from(response.data as Map);
      final rawUser = data['user'];
      final userJson = rawUser is Map
          ? Map<String, dynamic>.from(rawUser)
          : null;
      final token = (data['token'] ?? userJson?['token'])?.toString();

      if (userJson == null) {
        throw const Failure(message: 'Invalid response from server');
      }

      if (token != null && token.isNotEmpty) {
        await storageService.write('jwt', token);
        return UserModel.fromJson({...userJson, 'token': token});
      }

      return UserModel.fromJson(userJson);
    } on DioException catch (e) {
      final message = e.response?.data?['message'] ?? 'Registration failed';
      throw Failure(message: message.toString());
    } on Failure {
      rethrow;
    } catch (e) {
      throw Failure(message: e.toString());
    }
  }

  @override
  Future<void> logout() async {
    await storageService.deleteAll();
    try {
      await apiClient.dio.post('/auth/logout');
    } catch (_) {
      // Ignore errors during logout — token is already deleted locally
    }
  }
}
