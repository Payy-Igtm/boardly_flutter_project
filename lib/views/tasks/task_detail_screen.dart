import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:boardly_app/models/task_model.dart';

class TaskDetailScreen extends StatelessWidget {
  final String taskId;

  /// Opsional: jika Anda bisa mengoper `projectId` dari halaman sebelumnya,
  /// query akan lebih cepat dan spesifik.
  final String? projectId;

  const TaskDetailScreen({super.key, required this.taskId, this.projectId});

  @override
  Widget build(BuildContext context) {
    final Query<Map<String, dynamic>> taskQuery =
        projectId != null && projectId!.isNotEmpty
            ? FirebaseFirestore.instance
                .collection('projects')
                .doc(projectId)
                .collection('tasks')
                .where(FieldPath.documentId, isEqualTo: taskId)
                .limit(1)
            : FirebaseFirestore.instance
                .collectionGroup('tasks')
                .where(FieldPath.documentId, isEqualTo: taskId)
                .limit(1);

    return Scaffold(
      backgroundColor: const Color(0xFF0B1220),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B1220),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              size: 18, color: Colors.white70),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Task Detail',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: taskQuery.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF4F46E5)),
            );
          }

          if (snapshot.hasError) {
            return Center(child: Text('Terjadi kesalahan: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Text(
                  'Task tidak ditemukan.\nPastikan ID tugas sesuai dan sudah tersimpan di Firestore.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            );
          }

          final docSnapshot = snapshot.data!.docs.first;
          final task = TaskModel.fromFirestore(docSnapshot);

          return _TaskDetailBody(task: task, projectId: projectId);
        },
      ),
    );
  }
}

class _TaskDetailBody extends StatefulWidget {
  final TaskModel task;
  final String? projectId;

  const _TaskDetailBody({required this.task, required this.projectId});

  @override
  State<_TaskDetailBody> createState() => _TaskDetailBodyState();
}

class _TaskDetailBodyState extends State<_TaskDetailBody> {
  late final TextEditingController _editTitleController;
  late final TextEditingController _editDescController;
  late final TextEditingController _editLabelController;

  @override
  void initState() {
    super.initState();
    _editTitleController = TextEditingController(text: widget.task.title);
    _editDescController = TextEditingController(text: widget.task.desc);
    _editLabelController = TextEditingController(text: widget.task.label);
  }

  @override
  void dispose() {
    _editTitleController.dispose();
    _editDescController.dispose();
    _editLabelController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _TaskDetailBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.task.id != widget.task.id) {
      _editTitleController.text = widget.task.title;
      _editDescController.text = widget.task.desc;
      _editLabelController.text = widget.task.label;
    }
  }

  Future<void> _showEditDialog(BuildContext context) async {
    if (widget.projectId == null || widget.projectId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Tidak bisa edit: projectId tidak tersedia.')),
      );
      return;
    }

    _editTitleController.text = widget.task.title;
    _editDescController.text = widget.task.desc;
    _editLabelController.text = widget.task.label;

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setState) {
            return AlertDialog(
              title: const Text('Edit Task'),
              content: SingleChildScrollView(
                child: Column(
                  children: [
                    TextField(
                      controller: _editTitleController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Judul task',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editDescController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Deskripsi task',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editLabelController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Frontend, UI/UX, Backend',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final newTitle = _editTitleController.text.trim();
                    final newDesc = _editDescController.text.trim();
                    final newLabel = _editLabelController.text.trim();

                    if (newTitle.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Nama task tidak boleh kosong')),
                      );
                      return;
                    }

                    try {
                      await FirebaseFirestore.instance
                          .collection('projects')
                          .doc(widget.projectId!)
                          .collection('tasks')
                          .doc(widget.task.taskId)
                          .update({
                        'title': newTitle,
                        'desc': newDesc,
                        'label': newLabel,
                      });

                      if (dialogContext.mounted)
                        Navigator.pop(dialogContext, true);
                    } catch (e) {
                      if (!dialogContext.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Gagal edit task: $e')),
                      );
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == true && context.mounted) {
      Navigator.maybePop(context);
    }
  }

  Future<void> _showDeleteConfirmDialog(BuildContext context) async {
    if (widget.projectId == null || widget.projectId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Tidak bisa hapus: projectId tidak tersedia.')),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Task'),
          content: const Text('Apakah kamu yakin ingin menghapus task ini?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style:
                  ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await FirebaseFirestore.instance
          .collection('projects')
          .doc(widget.projectId!)
          .collection('tasks')
          .doc(widget.task.taskId)
          .delete();

      if (context.mounted) Navigator.pop(context);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus task: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;

    return Scaffold(
      backgroundColor: const Color(0xFF0B1220),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B1220),
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white70),
            onPressed: () => _showEditDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.white70),
            onPressed: () => _showDeleteConfirmDialog(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusPill(task.status),
            const SizedBox(height: 20),
            const Text(
              'Deskripsi',
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: Color(0xFFE5E7EB)),
            ),
            const SizedBox(height: 8),
            Text(
              task.desc.isEmpty ? 'Tidak ada deskripsi.' : task.desc,
              style: const TextStyle(color: Color(0xFFE5E7EB), height: 1.6),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const SizedBox(
                  width: 80,
                  child: Text('Assignee',
                      style: TextStyle(color: Color(0xFF94A3B8))),
                ),
                CircleAvatar(
                  radius: 12,
                  backgroundColor: const Color(0xFF4F46E5),
                  child: task.assigneeName.isNotEmpty
                      ? Text(
                          task.assigneeName
                              .trim()
                              .split(' ')
                              .first
                              .characters
                              .first
                              .toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : const Icon(Icons.person, size: 12, color: Colors.white),
                ),
                const SizedBox(width: 8),
                Text(
                  task.assigneeName.isEmpty
                      ? 'Belum ditugaskan'
                      : task.assigneeName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFE5E7EB),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const SizedBox(
                  width: 80,
                  child:
                      Text('Label', style: TextStyle(color: Color(0xFF94A3B8))),
                ),
                _buildLabelChip(task.label),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const SizedBox(
                  width: 80,
                  child: Text('Deadline',
                      style: TextStyle(color: Color(0xFF94A3B8))),
                ),
                const Icon(Icons.calendar_today,
                    size: 14, color: Color(0xFF8B5CF6)),
                const SizedBox(width: 6),
                Text(
                  task.deadline.isEmpty ? '-' : task.deadline,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFE5E7EB),
                  ),
                ),
              ],
            ),
            const Divider(height: 40, color: Color(0xFF263244)),
            const Text(
              'Komentar',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: Color(0xFFE5E7EB),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF0F1A2B),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF263244)),
              ),
              child: const Text(
                'Belum ada komentar. (Jika kamu simpan komentar di Firestore, nanti bagian ini bisa ditampilkan real.)',
                style: TextStyle(color: Color(0xFF94A3B8)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusPill(String status) {
    final normalized = status.toLowerCase().replaceAll(' ', '');
    Color textColor;
    Color borderColor;

    if (normalized == 'todo') {
      textColor = const Color(0xFF8B5CF6);
      borderColor = const Color(0xFF8B5CF6);
    } else if (normalized == 'inprogress') {
      textColor = const Color(0xFF22C55E);
      borderColor = const Color(0xFF22C55E);
    } else {
      textColor = const Color(0xFF38BDF8);
      borderColor = const Color(0xFF38BDF8);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1A2B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildLabelChip(String label) {
    Color labelColor = const Color(0xFFE5E7EB);
    Color borderColor = const Color(0xFF263244);

    if (label == 'UI/UX') {
      labelColor = const Color(0xFF8B5CF6);
      borderColor = const Color(0xFF8B5CF6);
    } else if (label == 'Frontend') {
      labelColor = const Color(0xFFF59E0B);
      borderColor = const Color(0xFFF59E0B);
    } else if (label == 'Backend') {
      labelColor = const Color(0xFF10B981);
      borderColor = const Color(0xFF10B981);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1A2B),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: labelColor,
          fontWeight: FontWeight.w800,
          fontSize: 11,
        ),
      ),
    );
  }
}
