import 'package:cloud_firestore/cloud_firestore.dart';

class ProjectModel {
  final String id;
  final String name;
  final String desc;
  final String deadline;
  final double progress;

  /// Firestore field wajib baru.
  /// Berisi daftar email anggota yang berhak mengakses project.
  final List<String> members;

  /// Backward-compat: field lama sebelum migrasi multi-user.
  final String userEmail;

  ProjectModel({
    required this.id,
    required this.name,
    required this.desc,
    required this.deadline,
    required this.progress,
    required this.members,
    required this.userEmail,
  });

  String get projectId => id;
  String get formattedDeadline => deadline;

  factory ProjectModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    final membersFromDoc = (data['members'] as List?)
            ?.whereType<String>()
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList() ??
        const <String>[];

    final emailLegacy = (data['userEmail'] as String?)?.trim() ?? '';

    // Fallback untuk data lama: kalau members tidak ada, jadikan userEmail sebagai 1 anggota.
    final resolvedMembers = membersFromDoc.isNotEmpty
        ? membersFromDoc
        : (emailLegacy.isNotEmpty ? <String>[emailLegacy] : const <String>[]);

    return ProjectModel(
      id: doc.id,
      name: (data['name'] as String?) ?? '',
      desc: (data['desc'] as String?) ?? (data['description'] as String?) ?? '',
      deadline: (data['deadline'] as String?) ?? '',
      progress: (data['progress'] as num?)?.toDouble() ?? 0.0,
      members: resolvedMembers,
      userEmail: emailLegacy,
    );
  }
}



