import '../models/task_model.dart';

abstract class TaskService {
  List<TaskModel> get tasks;
  Future<void> loadTasks();
  Future<void> createTask(TaskModel task);
  Future<void> updateTask(TaskModel task);
  Future<void> deleteTask(String id);
  Future<void> toggleTask(String id);
}

class DemoTaskService implements TaskService {
  final List<TaskModel> _tasks = [];

  @override
  List<TaskModel> get tasks => List.unmodifiable(_tasks);

  @override
  Future<void> loadTasks() async {
    await Future.delayed(const Duration(milliseconds: 200));
    if (_tasks.isNotEmpty) {
      return;
    }

    _tasks.addAll([
      TaskModel(
        id: 'task-1',
        title: 'Finalize project proposal',
        description: 'Prepare the executive summary and budget outline.',
        category: 'Work',
        priority: 'High',
        isCompleted: false,
        dueDate: DateTime.now().add(const Duration(days: 2)),
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      TaskModel(
        id: 'task-2',
        title: 'Review study notes',
        description: 'Go through the lecture notes for the upcoming assessment.',
        category: 'Study',
        priority: 'Medium',
        isCompleted: true,
        dueDate: DateTime.now().subtract(const Duration(days: 1)),
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
      TaskModel(
        id: 'task-3',
        title: 'Plan weekend trip',
        description: 'Book the destination and pack the essentials.',
        category: 'Personal',
        priority: 'Low',
        isCompleted: false,
        dueDate: DateTime.now().add(const Duration(days: 5)),
        createdAt: DateTime.now().subtract(const Duration(hours: 6)),
      ),
    ]);
  }

  @override
  Future<void> createTask(TaskModel task) async {
    await Future.delayed(const Duration(milliseconds: 150));
    _tasks.add(task);
  }

  @override
  Future<void> updateTask(TaskModel task) async {
    await Future.delayed(const Duration(milliseconds: 150));
    final index = _tasks.indexWhere((current) => current.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    await Future.delayed(const Duration(milliseconds: 150));
    _tasks.removeWhere((task) => task.id == id);
  }

  @override
  Future<void> toggleTask(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index != -1) {
      final task = _tasks[index];
      _tasks[index] = task.copyWith(isCompleted: !task.isCompleted);
    }
  }
}
