import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/task_service.dart';
import 'subtask_sheet.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({super.key, required this.task, required this.service});
  final Task task;
  final TaskService service;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final done = task.isComplete;

    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: scheme.error,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.delete_outline, color: scheme.onError),
      ),
      confirmDismiss: (_) => showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Delete task?'),
          content: Text('"${task.title}" will be permanently removed.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel')),
            TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text('Delete',
                    style: TextStyle(color: scheme.error))),
          ],
        ),
      ),
      onDismissed: (_) => service.deleteTask(task.id),
      child: Card(
        margin: const EdgeInsets.only(bottom: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: done ? 0 : 1,
        color: done ? scheme.surfaceContainerLowest : scheme.surface,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => service.toggleComplete(task),
          onLongPress: () => showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            builder: (_) => SubtaskSheet(task: task, service: service),
          ),
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      done
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: done ? Colors.green : scheme.outline,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          decoration:
                              done ? TextDecoration.lineThrough : null,
                          color: done ? scheme.outline : scheme.onSurface,
                        ),
                      ),
                    ),
                    if (task.subtasks.isNotEmpty)
                      Chip(
                        label: Text('${task.subtasks.length}'),
                        avatar: const Icon(Icons.list, size: 14),
                        padding: EdgeInsets.zero,
                        labelPadding:
                            const EdgeInsets.symmetric(horizontal: 4),
                        visualDensity: VisualDensity.compact,
                      ),
                    IconButton(
                      icon: const Icon(Icons.expand_more, size: 20),
                      tooltip: 'Manage subtasks',
                      onPressed: () => showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                              top: Radius.circular(20)),
                        ),
                        builder: (_) =>
                            SubtaskSheet(task: task, service: service),
                      ),
                    ),
                  ],
                ),
                if (task.subtasks.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.only(left: 34),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: task.subtasks
                          .map((s) => Padding(
                                padding:
                                    const EdgeInsets.only(bottom: 2),
                                child: Row(
                                  children: [
                                    Icon(Icons.subdirectory_arrow_right,
                                        size: 14,
                                        color: scheme.outline),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(s,
                                          style: TextStyle(
                                              fontSize: 12,
                                              color: scheme.outline)),
                                    ),
                                  ],
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
