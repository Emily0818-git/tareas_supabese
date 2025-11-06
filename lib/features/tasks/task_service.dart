// lib/features/tasks/task_service.dart
import 'package:supabase_flutter/supabase_flutter.dart';
import 'task_model.dart';

class TaskService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Lista *bajo demanda* (se usa para el botón de Refresh y pull-to-refresh)
  Future<List<Task>> listMyTasks() async {
    final uid = _client.auth.currentUser!.id;
    final res = await _client
        .from('tasks')
        .select()
        .eq('user_id', uid)
        .order('created_at', ascending: false);
    return (res as List)
        .map((m) => Task.fromMap(m as Map<String, dynamic>))
        .toList();
  }

  /// Stream en tiempo real (si luego quieres volver a usarlo)
  Stream<List<Task>> watchMyTasks() {
    final uid = _client.auth.currentUser!.id;
    return _client
        .from('tasks')
        .stream(primaryKey: ['id'])
        .eq('user_id', uid)
        .order('created_at', ascending: false)
        .map((rows) => rows.map((m) => Task.fromMap(m)).toList());
  }

  /// Crear tarea
  Future<void> createTask(
    String title, {
    String? description,
    DateTime? dueAt,
  }) async {
    final uid = _client.auth.currentUser!.id;
    await _client.from('tasks').insert({
      'user_id': uid,
      'title': title,
      'description': description,
      'due_at': dueAt?.toIso8601String(),
      'is_done': false,
    });
  }

  /// Actualizar tarea (parche)
  Future<void> updateTask(String id, Map<String, dynamic> patch) async {
    await _client.from('tasks').update(patch).eq('id', id);
  }

  /// Eliminar tarea
  Future<void> deleteTask(String id) async {
    await _client.from('tasks').delete().eq('id', id);
  }
}
