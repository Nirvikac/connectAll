import 'package:connect_all_mobile/core/storage/storage_service.dart';

class GetCachedUserUsecase {
  final StorageService storageService;
  GetCachedUserUsecase(this.storageService);

  Future<String?> call() async {
    return await storageService.read('jwt');
  }
}
