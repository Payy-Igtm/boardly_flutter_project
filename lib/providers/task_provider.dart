import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boardly_app/models/task_model.dart';
import 'package:boardly_app/services/database_service.dart';

final databaseServiceProvider = Provider((ref) => DatabaseService());

/// Provider untuk stream tasks berdasarkan `projectId`.
final tasksStreamProvider = StreamProvider.family<List<TaskModel>, String>((ref, projectId) {
  final dbService = ref.watch(databaseServiceProvider);
  return dbService.streamTasks(projectId);
});



