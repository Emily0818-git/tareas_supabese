import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'task_service.dart';
import 'task_model.dart';
import 'task_editor_sheet.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final service = TaskService();
  late Future<List<Task>> _futureTasks;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  void _loadTasks() {
    _futureTasks = service.listMyTasks();
  }

  Future<void> _refresh() async {
    setState(() {
      _loadTasks(); // vuelve a pedir datos
    });
    await Future.delayed(const Duration(milliseconds: 300)); // efecto visual
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis tareas'),
        actions: [
          IconButton(
            tooltip: 'Refrescar',
            icon: const Icon(Icons.refresh),
            onPressed: _refresh,
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: () => Supabase.instance.client.auth.signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: FutureBuilder<List<Task>>(
        future: _futureTasks,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }

          final tasks = snap.data ?? [];
          if (tasks.isEmpty) {
            return const Center(
              child: Text('No hay tareas. ¡Crea la primera!'),
            );
          }

          // Agregamos RefreshIndicator para permitir "pull to refresh"
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: tasks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final t = tasks[i];
                return Card(
                  child: ListTile(
                    leading: Checkbox(
                      value: t.isDone,
                      onChanged: (v) async {
                        await service.updateTask(t.id, {'is_done': v ?? false});
                        _refresh();
                      },
                    ),
                    title: Text(
                      t.title,
                      style: TextStyle(
                        decoration:
                            t.isDone
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                      ),
                    ),
                    subtitle: Text(t.description ?? ''),
                    trailing: PopupMenuButton<String>(
                      onSelected: (key) async {
                        if (key == 'edit') {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            builder:
                                (_) => TaskEditorSheet(
                                  initialTitle: t.title,
                                  initialDesc: t.description,
                                  initialDue: t.dueAt,
                                  onSubmit: (title, desc, due) async {
                                    await service.updateTask(t.id, {
                                      'title': title,
                                      'description': desc,
                                      'due_at': due?.toIso8601String(),
                                    });
                                    _refresh();
                                  },
                                ),
                          );
                        } else if (key == 'delete') {
                          await service.deleteTask(t.id);
                          _refresh();
                        }
                      },
                      itemBuilder:
                          (_) => const [
                            PopupMenuItem(value: 'edit', child: Text('Editar')),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Eliminar'),
                            ),
                          ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder:
                (_) => TaskEditorSheet(
                  onSubmit: (title, desc, due) async {
                    await service.createTask(
                      title,
                      description: desc,
                      dueAt: due,
                    );
                    _refresh();
                  },
                ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Nueva'),
      ),
    );
  }
}
