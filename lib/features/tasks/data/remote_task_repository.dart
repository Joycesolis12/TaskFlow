import 'package:dio/dio.dart';

import '../../../core/task_failure.dart';
import '../domain/task.dart';
import 'task_api_service.dart';
import 'task_repository.dart';

class RemoteTaskRepository implements TaskRepository {
  RemoteTaskRepository(this._apiService);

  final TaskApiService _apiService;

  final Map<int, Task> _createdTasks = {};
  final Map<int, Task> _updatedTasks = {};
  final Set<int> _deletedTaskIds = {};

  @override
  Future<List<Task>> getTasks() async {
    try {
      final serverTasks = await _apiService.getTasks();

      final tasksMap = <int, Task>{};

      for (final task in serverTasks) {
        if (!_deletedTaskIds.contains(task.id)) {
          tasksMap[task.id] = _updatedTasks[task.id] ?? task;
        }
      }

      tasksMap.addAll(_createdTasks);

      return List.unmodifiable(tasksMap.values);
    } on DioException catch (error) {
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        throw const TaskFailure('El servidor tardó demasiado.');
      }

      if (error.response?.statusCode != null) {
        throw TaskFailure(
          'La API respondió con HTTP ${error.response!.statusCode}.',
        );
      }

      throw const TaskFailure('Revisa tu conexión a internet.');
    } on FormatException {
      throw const TaskFailure('La API devolvió datos inesperados.');
    }
  }

  @override
  void save(Task task) {
    _updatedTasks[task.id] = task;
  }

  @override
  Future<Task> createTask(
    String title,
    String description,
    String priority,
  ) async {
    await _apiService.createTask(title);

    final task = Task(
      id: DateTime.now().microsecondsSinceEpoch,
      title: title,
      description: description,
      priority: priority,
      isCompleted: false,
      userId: TaskApiService.userId,
    );

    _createdTasks[task.id] = task;

    return task;
  }

  @override
  Future<void> updateTask(Task task) async {
    await _apiService.updateTask(task);

    if (_createdTasks.containsKey(task.id)) {
      _createdTasks[task.id] = task;
    } else {
      _updatedTasks[task.id] = task;
    }
  }

  @override
  Future<void> deleteTask(int id) async {
    await _apiService.deleteTask(id);

    _createdTasks.remove(id);
    _updatedTasks.remove(id);
    _deletedTaskIds.add(id);
  }
}
