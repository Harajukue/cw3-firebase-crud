import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/task_service.dart';

// Bottom sheet for managing nested subtasks on a single task
class SubtaskSheet extends StatefulWidget {
  const SubtaskSheet({super.key, required this.task, required this.service});
  final Task task;
  final TaskService service;

  @override
  State<SubtaskSheet> createState() => _SubtaskSheetState();
}

class _SubtaskSheetState extends State<SubtaskSheet> {
  late List<String> _subtasks;
  final _ctrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _subtasks = List.from(widget.task.subtasks);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    final updated = [..._subtasks, text];
    await widget.service.updateSubtasks(widget.task.id, updated);
    setState(() {
      _subtasks = updated;
      _ctrl.clear();
    });
  }

  Future<void> _remove(int index) async {
    final updated = List<String>.from(_subtasks)..removeAt(index);
    await widget.service.updateSubtasks(widget.task.id, updated);
    setState(() => _subtasks = updated);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.task.title,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium!
                      .copyWith(fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const Text('Subtasks',
              style: TextStyle(fontSize: 13, color: Colors.grey)),
          const SizedBox(height: 10),
          if (_subtasks.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('No subtasks yet.',
                  style: TextStyle(color: Colors.grey, fontSize: 13)),
            ),
          ..._subtasks.asMap().entries.map(
                (e) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.subdirectory_arrow_right,
                      size: 18, color: scheme.primary),
                  title: Text(e.value),
                  trailing: IconButton(
                    icon: const Icon(Icons.remove_circle_outline,
                        size: 20, color: Colors.red),
                    onPressed: () => _remove(e.key),
                  ),
                ),
              ),
          const Divider(),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  decoration: const InputDecoration(
                    hintText: 'Add a subtask…',
                    border: InputBorder.none,
                    isDense: true,
                  ),
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _add(),
                ),
              ),
              FilledButton(onPressed: _add, child: const Text('Add')),
            ],
          ),
        ],
      ),
    );
  }
}
