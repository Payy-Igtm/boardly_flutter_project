import 'package:boardly_app/providers/task_provider.dart';
import 'package:boardly_app/views/tasks/add_task_screen.dart';
import 'package:boardly_app/views/tasks/task_detail_screen.dart';
import 'package:boardly_app/views/projects/project_list_tab.dart';
import 'package:boardly_app/views/projects/project_overview_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProjectBoardScreen extends ConsumerStatefulWidget {
  final String projectId;
  final String projectName;

  const ProjectBoardScreen({
    super.key,
    required this.projectId,
    required this.projectName,
  });

  @override
  ConsumerState<ProjectBoardScreen> createState() => _ProjectBoardScreenState();
}

class _ProjectBoardScreenState extends ConsumerState<ProjectBoardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(tasksStreamProvider(widget.projectId));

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
        title: Text(
          widget.projectName,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert_rounded, color: Colors.white70),
            onPressed: () {},
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF8B5CF6),
          unselectedLabelColor: const Color(0xFF94A3B8),
          indicatorColor: const Color(0xFF8B5CF6),
          indicatorSize: TabBarIndicatorSize.tab,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          tabs: const [
            Tab(text: 'Board'),
            Tab(text: 'List'),
            Tab(text: 'Overview'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          tasksAsync.when(
            data: (tasks) => _buildKanbanBoard(tasks),
            loading: () => const Center(
              child: CircularProgressIndicator(color: Color(0xFF8B5CF6)),
            ),
            error: (err, _) => Center(
              child: Text(
                'Gagal memuat tugas: $err',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
          ProjectListTab(projectId: widget.projectId),
          tasksAsync.when(
            data: (tasks) => const ProjectOverviewScreen(),
            loading: () => const Center(
              child: CircularProgressIndicator(color: Color(0xFF8B5CF6)),
            ),
            error: (err, _) => Center(
              child: Text(
                'Gagal memuat overview: $err',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKanbanBoard(List<dynamic> allTasks) {
    final todoTasks = allTasks
        .where((t) =>
            t.status.toString().toLowerCase().replaceAll(' ', '') == 'todo')
        .toList();
    final inProgressTasks = allTasks
        .where((t) =>
            t.status.toString().toLowerCase().replaceAll(' ', '') ==
            'inprogress')
        .toList();
    final doneTasks = allTasks
        .where((t) =>
            t.status.toString().toLowerCase().replaceAll(' ', '') == 'done')
        .toList();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildKanbanColumn(
            title: 'To Do',
            count: todoTasks.length,
            tasks: todoTasks,
            status: 'todo',
          ),
          const SizedBox(width: 16),
          _buildKanbanColumn(
            title: 'In Progress',
            count: inProgressTasks.length,
            tasks: inProgressTasks,
            status: 'inprogress',
          ),
          const SizedBox(width: 16),
          _buildKanbanColumn(
            title: 'Done',
            count: doneTasks.length,
            tasks: doneTasks,
            status: 'done',
          ),
        ],
      ),
    );
  }

  Widget _buildKanbanColumn({
    required String title,
    required int count,
    required List<dynamic> tasks,
    required String status,
  }) {
    return SizedBox(
      width: 270,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B5CF6).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: const TextStyle(
                    color: Color(0xFF8B5CF6),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.separated(
              itemCount: tasks.length + 1,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (index == tasks.length) {
                  return _buildAddTaskButton(status);
                }

                final task = tasks[index];
                return _buildTaskCard(task);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(dynamic task) {
    Color labelColor = Colors.grey;
    Color labelBg = Colors.grey.withOpacity(0.12);

    if (task.label == 'UI/UX') {
      labelColor = const Color(0xFF8B5CF6);
      labelBg = const Color(0xFF8B5CF6).withOpacity(0.18);
    } else if (task.label == 'Frontend') {
      labelColor = const Color(0xFFF59E0B);
      labelBg = const Color(0xFFF59E0B).withOpacity(0.18);
    } else if (task.label == 'Backend') {
      labelColor = const Color(0xFF10B981);
      labelBg = const Color(0xFF10B981).withOpacity(0.18);
    }

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TaskDetailScreen(
              taskId: task.taskId,
              projectId: widget.projectId,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF0F1A2B),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF263244)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: labelBg,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                task.label,
                style: TextStyle(
                  color: labelColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              task.title,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Colors.white),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: const Color(0xFF8B5CF6),
                      child: Text(
                        task.assigneeName.isNotEmpty
                            ? task.assigneeName[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      task.assigneeName.isNotEmpty
                          ? task.assigneeName.split(' ')[0]
                          : 'No Name',
                      style: const TextStyle(
                          fontSize: 11, color: Color(0xFF94A3B8)),
                    ),
                  ],
                ),
                Text(
                  task.formattedDeadlineShort,
                  style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF94A3B8),
                      fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddTaskButton(String targetStatus) {
    return TextButton.icon(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddTaskScreen(
              projectId: widget.projectId,
            ),
          ),
        );
      },
      icon: const Icon(Icons.add, size: 16, color: Color(0xFF8B5CF6)),
      label: const Text(
        'Add Task',
        style: TextStyle(
          color: Color(0xFF8B5CF6),
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      ),
      style: TextButton.styleFrom(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }
}
