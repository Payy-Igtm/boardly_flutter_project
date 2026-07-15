import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:boardly_app/models/task_model.dart';
import 'package:boardly_app/views/tasks/task_detail_screen.dart';

class ProjectListTab extends StatelessWidget {
  final String projectId;

  const ProjectListTab({super.key, required this.projectId});

  @override
  Widget build(BuildContext context) {
    final stream = FirebaseFirestore.instance
        .collection('projects')
        .doc(projectId)
        .collection('tasks')
        .snapshots();

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF4F46E5)),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Gagal memuat tugas: ${snapshot.error}'),
          );
        }

        final docs = snapshot.data?.docs ?? [];

        final tasks = docs
            .map(TaskModel.fromFirestore)
            .where((t) => t.title.isNotEmpty || t.deadline.isNotEmpty)
            .toList();

        final todoTasks = tasks
            .where((t) => _normalizeStatus(t.status) == _StatusKey.todo)
            .toList();
        final inProgressTasks = tasks
            .where((t) => _normalizeStatus(t.status) == _StatusKey.inProgress)
            .toList();
        final doneTasks = tasks
            .where((t) => _normalizeStatus(t.status) == _StatusKey.done)
            .toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          children: [
            _buildCategoryTile(
              context: context,
              title: 'To Do (${todoTasks.length})',
              statusDotColor: const Color(0xFF4F46E5),
              initiallyExpanded: false,
              tasks: todoTasks,
              projectId: projectId,
            ),
            _buildCategoryTile(
              context: context,
              title: 'In Progress (${inProgressTasks.length})',
              statusDotColor: const Color(0xFFF59E0B),
              initiallyExpanded: false,
              tasks: inProgressTasks,
              projectId: projectId,
            ),
            _buildCategoryTile(
              context: context,
              title: 'Done (${doneTasks.length})',
              statusDotColor: const Color(0xFF10B981),
              initiallyExpanded: false,
              tasks: doneTasks,
              projectId: projectId,
            ),
            const SizedBox(height: 8),
          ],
        );
      },
    );
  }

  Widget _buildCategoryTile({
    required BuildContext context,
    required String title,
    required Color statusDotColor,
    required bool initiallyExpanded,
    required List<TaskModel> tasks,
    required String projectId,
  }) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: _StatusDot(color: statusDotColor),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E1E2F)),
          ),
          childrenPadding: const EdgeInsets.symmetric(horizontal: 12).copyWith(top: 0),
          children: tasks.isEmpty
              ? [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Text(
                      'Tidak ada task.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                ]
              : tasks
                  .map((task) => _TaskListItem(task: task, projectId: projectId))
                  .toList(),
        ),
      ),
    );
  }

  static String _normalizeStatus(String status) {
    return status.toLowerCase().replaceAll(' ', '');
  }
}

class _StatusKey {
  static const String todo = 'todo';
  static const String inProgress = 'inprogress';
  static const String done = 'done';
}

class _StatusDot extends StatelessWidget {
  final Color color;

  const _StatusDot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _TaskListItem extends StatelessWidget {
  final TaskModel task;
  final String projectId;

  const _TaskListItem({required this.task, required this.projectId});

  @override
  Widget build(BuildContext context) {
    final assigneeInitial = task.assigneeName.isNotEmpty
        ? task.assigneeName.trim().characters.first.toUpperCase()
        : '?';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Card(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => TaskDetailScreen(
                  taskId: task.id,
                  projectId: projectId,
                ),
              ),
            );
          },
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            title: Text(
              task.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E1E2F)),
            ),
            subtitle: Text(
              task.deadline.isEmpty ? '-' : task.deadline,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            trailing: CircleAvatar(
              radius: 13,
              backgroundColor: const Color(0xFF4F46E5),
              child: Text(
                assigneeInitial,
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

