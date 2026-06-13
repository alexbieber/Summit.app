import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/api_models.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_host_tokens.dart';
import '../../../shared/widgets/summit_host/ef_event_scaffold.dart';

class TasksListScreen extends ConsumerStatefulWidget {
  const TasksListScreen({super.key});

  @override
  ConsumerState<TasksListScreen> createState() => _TasksListScreenState();
}

class _TasksListScreenState extends ConsumerState<TasksListScreen> with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allAsync = ref.watch(tasksListProvider);
    final mineAsync = ref.watch(myTasksProvider);

    return EfEventScaffold(
      title: 'Tasks',
      floatingActionButton: FloatingActionButton(
        backgroundColor: EfColors.champagneGold,
        onPressed: () => _createTask(context),
        child: const Icon(Icons.add, color: EfColors.backgroundBase),
      ),
      child: Column(
        children: [
          TabBar(
            controller: _tabs,
            labelColor: EfColors.accentElectric,
            unselectedLabelColor: EfColors.textSecondary,
            indicatorColor: EfColors.champagneGold,
            tabs: const [Tab(text: 'All tasks'), Tab(text: 'My tasks')],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _taskList(allAsync),
                _taskList(mineAsync),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _taskList(AsyncValue<List<TaskModel>> async) {
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator(color: EfColors.accentElectric)),
      error: (e, _) => Center(child: Text('$e')),
      data: (tasks) {
        if (tasks.isEmpty) {
          return Center(child: Text('No tasks', style: EfText.bodyMd.copyWith(color: EfColors.textSecondary)));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(EfSpacing.marginX),
          itemCount: tasks.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, i) => _TaskTile(task: tasks[i]),
        );
      },
    );
  }

  Future<void> _createTask(BuildContext context) async {
    final eventId = ref.read(selectedEventIdProvider);
    if (eventId == null) return;
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: EfColors.surfaceModal,
        title: Text('New task', style: EfText.headlineSm),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(hintText: 'Title'), style: EfText.bodyMd),
            TextField(controller: descController, decoration: const InputDecoration(hintText: 'Description'), style: EfText.bodyMd),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Create')),
        ],
      ),
    );
    if (ok != true || titleController.text.trim().isEmpty) return;
    try {
      await ref.read(tasksRepositoryProvider).create(eventId, {
        'title': titleController.text.trim(),
        if (descController.text.isNotEmpty) 'description': descController.text.trim(),
        'priority': 'MEDIUM',
        'phase': 'PRE_EVENT',
      });
      ref.invalidate(tasksListProvider);
      ref.invalidate(myTasksProvider);
    } on ApiException catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({required this.task});
  final TaskModel task;

  Color _statusColor(String status) {
    switch (status) {
      case 'DONE':
        return EfColors.successEmerald;
      case 'IN_PROGRESS':
        return EfColors.accentElectric;
      case 'BLOCKED':
        return EfColors.warningAmber;
      default:
        return EfColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: EfColors.surfaceCard,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => context.push('/tasks/${task.id}'),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: EfColors.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(task.title, style: EfText.bodyMd.copyWith(fontWeight: FontWeight.w600))),
                  Text(task.status, style: EfText.labelCaps.copyWith(fontSize: 10, color: _statusColor(task.status))),
                ],
              ),
              if (task.assigneeNames.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(task.assigneeNames.join(', '), style: EfText.bodyMd.copyWith(fontSize: 12, color: EfColors.textSecondary)),
              ],
              if (task.priority != null) ...[
                const SizedBox(height: 4),
                Text(task.priority!, style: EfText.labelCaps.copyWith(fontSize: 9, color: EfColors.champagneGold)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
