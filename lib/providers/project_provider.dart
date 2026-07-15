import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:boardly_app/models/project_model.dart';
import 'package:boardly_app/services/database_service.dart';

final databaseServiceProvider = Provider((ref) => DatabaseService());

final projectsStreamProvider = StreamProvider<List<ProjectModel>>((ref) {
  final dbService = ref.watch(databaseServiceProvider);

  // Menggunakan stream autentikasi bawaan Firebase agar 100% reaktif dan bebas eror tipe data
  return FirebaseAuth.instance.idTokenChanges().asyncExpand((user) {
    final email = user?.email;

    if (email == null || email.trim().isEmpty) {
      return Stream.value(<ProjectModel>[]);
    }

    // Ambil data dari database berdasarkan email user yang sedang login aktif
    return dbService.streamProjectsByMemberEmail(email.trim());
  });
});