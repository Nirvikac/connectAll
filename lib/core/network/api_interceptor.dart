import 'package:dio/dio.dart';
import '../storage/storage_service.dart';

class ApiInterceptor extends Interceptor {
  final StorageService storageService;

  ApiInterceptor({required this.storageService});

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Read token from secure storage and attach to every request
    final token = await storageService.read('jwt');
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  // Runs AFTER every successful response comes back
  @override
  void onResponse(Response response, handler) {
    // you can inspect or transform the response here
    handler.next(response); // ← pass it through
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Token expired — clear storage
    if (err.response?.statusCode == 401) {
      storageService.deleteAll();
    }
    handler.next(err);
  }
}
