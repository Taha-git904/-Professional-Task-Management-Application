import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/task_model.dart';
import 'task_service.dart';

class FirebaseTaskService implements TaskService {
  FirebaseTaskService({required this.userId});

  final String userId;
  final List<TaskModel> _tasks = [];

  CollectionReference<Map<String, dynamic>> get _taskCollection => FirebaseFirestore.instance
      .collection('users')
      .doc(userId)
      .collection('tasks');

  @override
  List<TaskModel> get tasks => List.unmodifiable(_tasks);

  @override
  Future<void> loadTasks() async {
    final snapshot = await _taskCollection.orderBy('dueDate').get();
    _tasks
      ..clear()
      ..addAll(snapshot.docs.map((doc) => TaskModel.fromMap(doc.id, doc.data())));
  }

  @override
  Future<void> createTask(TaskModel task) async {
    final doc = await _taskCollection.add(task.toMap());
    _tasks.add(task.copyWith(id: doc.id));
  }

  @override
  Future<void> updateTask(TaskModel task) async {
    await _taskCollection.doc(task.id).set(task.toMap());
    final index = _tasks.indexWhere((current) => current.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    await _taskCollection.doc(id).delete();
    _tasks.removeWhere((task) => task.id == id);
  }

  @override
  Future<void> toggleTask(String id) async {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index == -1) {
      return;
    }
    final task = _tasks[index];
    final updatedTask = task.copyWith(isCompleted: !task.isCompleted);
    await _taskCollection.doc(id).set(updatedTask.toMap());
    _tasks[index] = updatedTask;
  }
}
