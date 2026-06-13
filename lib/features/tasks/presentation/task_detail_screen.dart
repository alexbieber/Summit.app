import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/api_models.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_host_tokens.dart';
import '../../../shared/widgets/summit_host/ef_event_scaffold.dart';
import '../../../shared/widgets/summit_host/ef_gold_button.dart';

final taskCommentsProvider = FutureProvider.family<List<TaskCommentModel>, String>((ref, taskId) async {
  final eventId = ref.watch(selectedEventIdProvider);
  if (eventId == null) return [];
  return ref.watch(tasksRepositoryProvider).listComments(eventId, taskId);
});

class TaskDetailScreen extends ConsumerStatefulWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  @override
  ConsumerState<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends ConsumerState<TaskDetailScreen> {
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(tasksListProvider);
    final commentsAsync = ref.watch(taskCommentsProvider(widget.taskId));

    return EfEventScaffold(
      title: 'Task',
      actions: [
        PopupMenuButton<String>(
          onSelected: (s) => _updateStatus(s),
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'TODO', child: Text('To do')),
            PopupMenuItem(value: 'IN_PROGRESS', child: Text('In progress')),
            PopupMenuItem(value: 'BLOCKED', child: Text('Blocked')),
            PopupMenuItem(value: 'DONE', child: Text('Done')),
          ],
        ),
      ],
      child: tasksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (tasks) {
          final task = tasks.where((t) => t.id == widget.taskId).firstOrNull;
          if (task == null) return const Center(child: Text('Task not found'));
          return ListView(
            padding: const EdgeInsets.all(EfSpacing.marginX),
            children: [
              Text(task.title, style: EfText.cormorantTitle),
              const SizedBox(height: 8),
              Text(task.status, style: EfText.labelCaps.copyWith(color: EfColors.accentElectric)),
              if (task.description != null) ...[
                const SizedBox(height: 16),
                Text(task.description!, style: EfText.bodyMd),
              ],
              if (task.blockedNote != null) ...[
                const SizedBox(height: 12),
                Text('Blocked: ${task.blockedNote}', style: EfText.bodyMd.copyWith(color: EfColors.warningAmber)),
              ],
              const SizedBox(height: 32),
              Text('COMMENTS', style: EfText.labelCaps),
              const SizedBox(height: 12),
              commentsAsync.when(
                loading: () => const CircularProgressIndicator(strokeWidth: 2),
                error: (e, _) => Text('$e'),
                data: (comments) => Column(
                  children: [
                    ...comments.map((c) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: EfColors.surfaceCard,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: EfColors.borderSubtle),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(c.authorName ?? 'User', style: EfText.labelCaps.copyWith(fontSize: 10)),
                              Text(c.body, style: EfText.bodyMd),
                            ],
                          ),
                        )),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _commentController,
                      style: EfText.bodyMd,
                      decoration: InputDecoration(
                        hintText: 'Add comment…',
                        filled: true,
                        fillColor: EfColors.surfaceCard,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    EfGoldButton(label: 'Post comment', onPressed: _postComment),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _updateStatus(String status) async {
    final eventId = ref.read(selectedEventIdProvider);
    if (eventId == null) return;
    try {
      await ref.read(tasksRepositoryProvider).update(eventId, widget.taskId, {'status': status});
      ref.invalidate(tasksListProvider);
      ref.invalidate(myTasksProvider);
      setState(() {});
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _postComment() async {
    final eventId = ref.read(selectedEventIdProvider);
    final body = _commentController.text.trim();
    if (eventId == null || body.isEmpty) return;
    try {
      await ref.read(tasksRepositoryProvider).addComment(eventId, widget.taskId, body);
      _commentController.clear();
      ref.invalidate(taskCommentsProvider(widget.taskId));
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
}
