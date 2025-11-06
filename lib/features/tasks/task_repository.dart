import 'package:supabase_flutter/supabase_flutter.dart';
import 'task_model.dart';

class TaskRepository {
  final _client = Supabase.instance.client;

  Future<List<Task>> listMyTasks() async {
    final res = await _client
        .from('tasks')
        .select()
        .order('created_at', ascending: false);
    return (res as List)
        .map((e) => Task.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> createTask(Task t) async {
    final uid = _client.auth.currentUser!.id;
    final data = t.toInsert()..['user_id'] = uid;
    await _client.from('tasks').insert(data);
  }

  Future<void> updateTask(String id, Map<String, dynamic> patch) async {
    await _client.from('tasks').update(patch).eq('id', id);
  }

  Future<void> deleteTask(String id) async {
    await _client.from('tasks').delete().eq('id', id);
  }

  Stream<List<Task>> watchMyTasks() {
    final uid = _client.auth.currentUser!.id;
    // Canal en tiempo real (Postgres Changes)
    return _client
        .from('tasks')
        .stream(primaryKey: ['id'])
        .eq('user_id', uid)
        .order('created_at', ascending: false)
        .map((rows) => rows.map((e) => Task.fromMap(e)).toList());
  }
}
