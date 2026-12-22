import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task.dart';

class FirestoreTaskService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static void enableOfflinePersistence() {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  }

  CollectionReference<Map<String, dynamic>> _tasksRef(String uid) {
    return _db.collection('users').doc(uid).collection('tasks');
  }

  Stream<List<Task>> watchTasks(String uid) {
    return _tasksRef(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Task.fromJson({...doc.data(), 'id': doc.id}))
              .toList(),
        );
  }

  Future<void> upsertTask(String uid, Task task) {
    return _tasksRef(uid).doc(task.id).set(task.toJson());
  }

  Future<void> deleteTask(String uid, String taskId) {
    return _tasksRef(uid).doc(taskId).delete();
  }

  Future<void> ensureUserProfile({
    required String uid,
    required String displayName,
    required String email,
  }) {
    return _db.collection('users').doc(uid).set(
      {
        'displayName': displayName,
        'email': email,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      SetOptions(merge: true),
    );
  }
}
