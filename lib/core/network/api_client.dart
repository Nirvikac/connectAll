import 'package:connect_all_mobile/core/network/network_constants.dart';
import 'package:connect_all_mobile/core/storage/storage_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'api_interceptor.dart';

class ApiClient {
  late final Dio _dio;
  final StorageService storageService;

  ApiClient({required this.storageService}) {
    _initDio();
  }

  Dio get dio => _dio;

  void _initDio() {
    final options = BaseOptions(
      baseUrl: NetworkConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );

    _dio = Dio(options);

    // Attach token to every request automatically
    _dio.interceptors.add(ApiInterceptor(storageService: storageService));

    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(requestBody: true, responseBody: true),
      );
    }
  }
}
