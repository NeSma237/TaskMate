import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class FirebaseStorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Uploads an image or document attachment for a task and returns its URL.
  Future<String> uploadTaskAttachment({
    required String uid,
    required String taskId,
    required String fileName,
    required File file,
  }) async {
    final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final ref = _storage
        .ref()
        .child('users')
        .child(uid)
        .child('tasks')
        .child(taskId)
        .child(safeName);

    final snapshot = await ref.putFile(file);
    return snapshot.ref.getDownloadURL();
  }

  Future<void> deleteAttachmentByUrl(String url) async {
    try {
      await _storage.refFromURL(url).delete();
    } catch (_) {
      // Ignore missing or already-removed objects.
    }
  }
}
