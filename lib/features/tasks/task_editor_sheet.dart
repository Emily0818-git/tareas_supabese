import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TaskEditorSheet extends StatefulWidget {
  final String? initialTitle;
  final String? initialDesc;
  final DateTime? initialDue;
  final void Function(String title, String? desc, DateTime? due) onSubmit;

  const TaskEditorSheet({
    super.key,
    this.initialTitle,
    this.initialDesc,
    this.initialDue,
    required this.onSubmit,
  });

  @override
  State<TaskEditorSheet> createState() => _TaskEditorSheetState();
}

class _TaskEditorSheetState extends State<TaskEditorSheet> {
  late final titleCtrl = TextEditingController(text: widget.initialTitle);
  late final descCtrl = TextEditingController(text: widget.initialDesc);
  DateTime? due;

  @override
  void initState() {
    super.initState();
    due = widget.initialDue;
  }

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('yyyy-MM-dd HH:mm');
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.initialTitle == null ? 'Nueva tarea' : 'Editar tarea',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: titleCtrl,
            decoration: const InputDecoration(labelText: 'Título'),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: descCtrl,
            decoration: const InputDecoration(labelText: 'Descripción'),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final d = await showDatePicker(
                      context: context,
                      firstDate: DateTime.now().subtract(
                        const Duration(days: 0),
                      ),
                      lastDate: DateTime.now().add(const Duration(days: 3650)),
                      initialDate: due ?? DateTime.now(),
                    );
                    if (d == null) return;
                    final t = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(
                        due ?? DateTime.now(),
                      ),
                    );
                    setState(() {
                      due = DateTime(
                        d.year,
                        d.month,
                        d.day,
                        t?.hour ?? 0,
                        t?.minute ?? 0,
                      );
                    });
                  },
                  child: Text(
                    due == null ? 'Elegir fecha' : dateFmt.format(due!),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Quitar fecha',
                onPressed: () => setState(() => due = null),
                icon: const Icon(Icons.clear),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () {
              widget.onSubmit(
                titleCtrl.text.trim().isEmpty
                    ? 'Sin título'
                    : titleCtrl.text.trim(),
                descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim(),
                due,
              );
              Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}
