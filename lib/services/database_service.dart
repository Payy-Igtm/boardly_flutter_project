import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

// NOTE: DatabaseService mendukung skema baru multi-user:
// projects/{projectId}/tasks/{taskId}
// projects/{projectId}/notifications/{notificationId}

import 'package:boardly_app/models/project_model.dart';
import 'package:boardly_app/models/task_model.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instanceFor(
    app: Firebase.app(),
  );

  // NOTE: menjaga agar tidak ada skema/ signature lama yang dipanggil UI.


  Stream<List<ProjectModel>> streamProjectsByMemberEmail(String memberEmail) {
    return _db
        .collection('projects')
        .where('members', arrayContains: memberEmail)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ProjectModel.fromFirestore(doc))
              .toList(),
        );
  }


  Future<void> addProject({
    required String name,
    required String desc,
    required String deadline,
    required List<String> members,
    double progress = 0.0,
  }) async {
    final normalizedMembers = members
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList();

    final legacyUserEmail = normalizedMembers.isNotEmpty ? normalizedMembers.first : '';

    await _db.collection('projects').add({
      'name': name,
      'desc': desc,
      'deadline': deadline,
      'progress': progress,

      // Multi-user isolation field wajib
      'members': normalizedMembers,

      // Backward-compat untuk data lama UI/service lain
      'userEmail': legacyUserEmail,

      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<TaskModel>> streamTasks(String projectId) {
    return _db
        .collection('projects')
        .doc(projectId)
        .collection('tasks')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => TaskModel.fromFirestore(doc))
              .toList(),
        );
  }

  Future<void> addTask(String projectId, TaskModel task) async {
    await _db
        .collection('projects')
        .doc(projectId)
        .collection('tasks')
        .add(task.toMap(projectId));
  }


  Future<void> updateTaskStatus({
    required String projectId,
    required String taskId,
    required String newStatus,
  }) async {
    await _db
        .collection('projects')
        .doc(projectId)
        .collection('tasks')
        .doc(taskId)
        .update({'status': newStatus});
  }

  // Invitations (Undangan)
  Stream<List<Map<String, dynamic>>> streamPendingInvitationsForUser(String invitedEmail) {
    final normalized = invitedEmail.trim();
    if (normalized.isEmpty) {
      return const Stream<List<Map<String, dynamic>>>.empty();
    }

    return _db
        .collection('invitations')
        .where('invitedEmail', isEqualTo: normalized)
        .where('status', isEqualTo: 'pending')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((d) => ({'id': d.id, ...d.data()}))
              .toList(),
        );
  }

  Future<void> acceptInvitation({
    required String invitationId,
    required String currentUserEmail,
    required String projectId,
  }) async {
    final current = currentUserEmail.trim();
    if (current.isEmpty) return;

    final invitationRef = _db.collection('invitations').doc(invitationId);
    final projectRef = _db.collection('projects').doc(projectId);

    await _db.runTransaction((txn) async {
      final invSnap = await txn.get(invitationRef);
      if (!invSnap.exists) return;

      final invData = (invSnap.data() as Map<String, dynamic>?) ?? <String, dynamic>{};
      final status = (invData['status'] as String?)?.trim() ?? 'pending';
      if (status != 'pending') return;

      // 1) update invitation status
      txn.update(invitationRef, {'status': 'accepted'});

      // 2) add member to project
      txn.update(projectRef, {
        'members': FieldValue.arrayUnion([current]),
      });
    });
  }

  Future<void> rejectInvitation({required String invitationId}) async {
    final invitationRef = _db.collection('invitations').doc(invitationId);

    // simple approach: set status rejected
    await invitationRef.update({'status': 'rejected'});
  }

  // NOTE: skema notifikasi project lama masih ada (tetap dipertahankan agar fitur lain tidak rusak).
  // Notifications per-project
  Stream<List<Map<String, dynamic>>> streamNotifications(String projectId) {
    return _db
        .collection('projects')
        .doc(projectId)
        .collection('notifications')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((d) => ({'id': d.id, ...d.data()}))
            .toList());
  }

  Future<void> addNotification({
    required String projectId,
    required String message,
    required bool isRead,
  }) async {
    await _db
        .collection('projects')
        .doc(projectId)
        .collection('notifications')
        .add({
      'message': message,
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': isRead,
    });
  }

  Future<void> markAllNotificationsRead(String projectId) async {
    final querySnap = await _db
        .collection('projects')
        .doc(projectId)
        .collection('notifications')
        .where('isRead', isEqualTo: false)
        .get();

    final batch = _db.batch();
    for (final doc in querySnap.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  /// Hapus project beserta subkoleksi `tasks` dan `notifications`.
  ///
  /// Firestore tidak menghapus subkoleksi otomatis saat doc project dihapus,
  /// jadi perlu hapus manual.
  ///
  /// NOTE:
  /// - Untuk `invitations` tidak dihapus agar fitur/history undangan lain
  ///   tidak ikut hilang. Jika ingin ikut dihapus, tambahkan query.
  Future<void> deleteProject(String projectId) async {
    final projectRef = _db.collection('projects').doc(projectId);

    // Hapus tasks subkoleksi
    final tasksSnap = await projectRef.collection('tasks').get();
    for (final doc in tasksSnap.docs) {
      await doc.reference.delete();
    }

    // Hapus notifications subkoleksi
    final notifSnap = await projectRef.collection('notifications').get();
    for (final doc in notifSnap.docs) {
      await doc.reference.delete();
    }

    // Hapus doc project
    await projectRef.delete();
  }
}





