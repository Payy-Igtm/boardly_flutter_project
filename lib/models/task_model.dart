import 'package:cloud_firestore/cloud_firestore.dart';

class TaskModel {
  final String id;
  final String projectId;
  final String title;
  final String desc;

  /// Email anggota project yang ditugaskan.
  final String assignee;

  final String label;
  final String deadline;
  final String status;

  /// Untuk kompatibilitas UI lama.
  final String assigneeName;

  TaskModel({
    required this.id,
    required this.projectId,
    required this.title,
    required this.desc,
    required this.assignee,
    required this.label,
    required this.deadline,
    required this.status,
    required this.assigneeName,
  });

  String get taskId => id;
  String? get assigneeAvatar => null;
  String get formattedDeadlineShort => deadline;

  factory TaskModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    // Legacy fields (skema lama)
    final assigneeEmailLegacy = (data['assignee'] as String?)?.trim() ?? '';
    final assigneeNameLegacy = (data['assigneeName'] as String?)?.trim() ?? '';

    // Skema baru (AddTaskScreen menyimpan array email ke `assignees`)
    final List<dynamic> assigneesRaw = (data['assignees'] as List?) ?? const [];
    final List<String> assignees = assigneesRaw
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final primaryAssigneeEmail = assignees.isNotEmpty ? assignees.first : '';

    // Ambil nama tampilan dari email pertama yang dipilih.
    // Contoh: nama@domain.com -> nama
    final primaryAssigneeName = primaryAssigneeEmail.isNotEmpty
        ? primaryAssigneeEmail.split('@').first
        : '';

    return TaskModel(
      id: doc.id,
      projectId: data['projectId'] ?? '',
      title: (data['title'] as String?)?.trim() ?? '',
      desc: (data['desc'] as String?)?.trim() ?? (data['description'] as String?)?.trim() ?? '',
      // Prioritaskan skema baru; fallback ke legacy.
      assignee: primaryAssigneeEmail.isNotEmpty ? primaryAssigneeEmail : assigneeEmailLegacy,
      label: (data['label'] as String?)?.trim() ?? '',
      deadline: (data['deadline'] as String?)?.trim() ?? '',
      status: (data['status'] as String?)?.trim() ?? 'todo',
      // Prioritaskan legacy assigneeName jika ada, selain itu gunakan primaryAssigneeName.
      assigneeName: assigneeNameLegacy.isNotEmpty ? assigneeNameLegacy : primaryAssigneeName,
    );
  }

  Map<String, dynamic> toMap(String projectId) {
    return {
      'projectId': projectId,
      'title': title,
      'desc': desc,
      'assignee': assignee,
      'assigneeName': assigneeName,
      'label': label,
      'deadline': deadline,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}

