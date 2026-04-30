import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/task_service.dart';
import '../widgets/task_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _service = TaskService();
  final _ctrl = TextEditingController();
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _ctrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _addTask() async {
    final title = _ctrl.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task name cannot be empty.')),
      );
      return;
    }
    await _service.addTask(title);
    _ctrl.clear();
  }

  List<Task> _filtered(List<Task> tasks) {
    if (_query.isEmpty) return tasks;
    return tasks
        .where((t) => t.title.toLowerCase().contains(_query.toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        title: const Text('Task Manager',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search tasks…',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
                isDense: true,
                filled: true,
                fillColor: scheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // ── Add task input ────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    decoration: InputDecoration(
                      hintText: 'New task…',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                    ),
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _addTask(),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  onPressed: _addTask,
                  style: FilledButton.styleFrom(
                      minimumSize: const Size(56, 48)),
                  child: const Icon(Icons.add),
                ),
              ],
            ),
          ),

          // ── Task list from Firestore ──────────────────
          Expanded(
            child: StreamBuilder<List<Task>>(
              stream: _service.streamTasks(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error: ${snapshot.error}',
                        style: const TextStyle(color: Colors.red)),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final tasks = _filtered(snapshot.data ?? []);
                final pending = tasks.where((t) => !t.isComplete).toList();
                final done = tasks.where((t) => t.isComplete).toList();

                if (tasks.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.checklist,
                            size: 64, color: scheme.outlineVariant),
                        const SizedBox(height: 12),
                        Text(
                          _query.isEmpty
                              ? 'No tasks yet.\nAdd one above!'
                              : 'No tasks match "$_query".',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: scheme.outlineVariant),
                        ),
                      ],
                    ),
                  );
                }

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                  children: [
                    if (pending.isNotEmpty) ...[
                      _SectionLabel(
                          '${pending.length} pending',
                          scheme.primary),
                      ...pending.map((t) =>
                          TaskTile(task: t, service: _service)),
                    ],
                    if (done.isNotEmpty) ...[
                      _SectionLabel(
                          '${done.length} completed', Colors.green),
                      ...done.map(
                          (t) => TaskTile(task: t, service: _service)),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: StreamBuilder<List<Task>>(
        stream: _service.streamTasks(),
        builder: (context, snapshot) {
          final count = snapshot.data?.length ?? 0;
          if (count == 0) return const SizedBox.shrink();
          final doneCount =
              snapshot.data?.where((t) => t.isComplete).length ?? 0;
          return FloatingActionButton.extended(
            onPressed: null,
            icon: const Icon(Icons.bar_chart),
            label: Text('$doneCount / $count done'),
          );
        },
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label, this.color);
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            color: color),
      ),
    );
  }
}
