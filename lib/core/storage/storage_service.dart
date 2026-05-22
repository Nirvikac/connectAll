import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageService {
  final FlutterSecureStorage _storage;

  StorageService() : _storage = const FlutterSecureStorage();

  // write for storing data securely
  Future<void> write(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  // read for retrieving stored data
  Future<String?> read(String key) async {
    return await _storage.read(key: key);
  }

  // delete for removing a specific key-value pair
  Future<void> delete(String key) async {
    await _storage.delete(key: key);
  }

  // deleteAll for clearing all stored data
  Future<void> deleteAll() async {
    await _storage.deleteAll();
  }
}
