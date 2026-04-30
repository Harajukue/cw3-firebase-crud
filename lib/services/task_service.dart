import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task.dart';

class TaskService {
  final CollectionReference _col =
      FirebaseFirestore.instance.collection('tasks');

  // ── Create ─────────────────────────────────────────────
  Future<void> addTask(String title) => _col.add(
        Task(
          id: '',
          title: title.trim(),
          createdAt: DateTime.now(),
        ).toMap(),
      );

  // ── Read (real-time stream) ────────────────────────────
  Stream<List<Task>> streamTasks() => _col
      .orderBy('createdAt', descending: false)
      .snapshots()
      .map((snap) => snap.docs
          .map((d) => Task.fromMap(d.id, d.data() as Map<String, dynamic>))
          .toList());

  // ── Update — toggle completion ─────────────────────────
  Future<void> toggleComplete(Task task) =>
      _col.doc(task.id).update({'isComplete': !task.isComplete});

  // ── Update — subtasks ──────────────────────────────────
  Future<void> updateSubtasks(String taskId, List<String> subtasks) =>
      _col.doc(taskId).update({'subtasks': subtasks});

  // ── Delete ─────────────────────────────────────────────
  Future<void> deleteTask(String taskId) => _col.doc(taskId).delete();
}
