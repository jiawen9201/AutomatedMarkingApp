// File: storage_repository.dart
// Description: Provides methods to interact with Firebase Storage, including retrieving file download URLs. 

import 'package:automark/src/exceptions/exceptions.dart';
import 'package:automark/src/features/core/controllers/network_controller.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';

class StorageRepository {
  // Provides a singleton instance of StorageRepository using GetX's dependency injection
  static StorageRepository get instance => Get.find();
  final networkController = Get.find<NetworkController>();

  // Firebase Storage instance
  final _storage = FirebaseStorage.instance;

  /// Returns the download URL of a file stored in Firebase Storage.
  Future<String?> getDownloadURL(String filePath) async {
    try {
      networkController.checkConnectionBeforeAPICall();
      final fileRef = _storage.ref().child(filePath);
      return await fileRef.getDownloadURL();
    }
    // Catch Firebase Storage-specific exceptions
    on FirebaseException catch (e) {
      final ex = TExceptions.fromCode(e.code);
      throw ex;
    }
    // Handle any other exceptions
    catch (e) {
      final ex = e is TExceptions ? e : const TExceptions();
      throw ex;
    }
  }
}
