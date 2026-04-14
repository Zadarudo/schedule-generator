import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/task_list_item.dart';
import '../widgets/add_task_sheet.dart';

class TasksScreen extends StatelessWidget {
  final VoidCallback? onNavigateToSchedule;
  const TasksScreen({super.key, this.onNavigateToSchedule});

  void _showAddTask(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const AddTaskSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F8),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            pinned: true,
            backgroundColor: AppTheme.primary,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              title: const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('My Tasks',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.w500)),
                  Text('Add tasks to generate your schedule',
                      style:
                          TextStyle(fontSize: 12, color: AppTheme.primarySubtle)),
                ],
              ),
              background: Container(color: AppTheme.primary),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.add, color: Colors.white),
                onPressed: () => _showAddTask(context),
              ),
            ],
          ),
          Consumer<AppState>(
            builder: (context, state, _) {
              if (state.tasks.isEmpty) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.checklist_rounded,
                            size: 52, color: Colors.grey[300]),
                        const SizedBox(height: 16),
                        const Text('No tasks yet',
                            style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF333333))),
                        const SizedBox(height: 6),
                        const Text('Tap + to add your first task',
                            style: TextStyle(
                                fontSize: 14, color: Color(0xFF888888))),
                        const SizedBox(height: 24),
                        OutlinedButton.icon(
                          onPressed: () => _showAddTask(context),
                          icon: const Icon(Icons.add),
                          label: const Text('Add task'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.primary,
                            side: const BorderSide(color: AppTheme.primary),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) {
                      if (i < state.tasks.length) {
                        final task = state.tasks[i];
                        return TaskListItem(
                          task: task,
                          onDelete: () => state.removeTask(task.id),
                          onToggle: () => state.toggleTaskComplete(task.id),
                        ).animate().fadeIn(duration: 200.ms, delay: (i * 40).ms);
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 8, bottom: 16),
                        child: _GenerateButton(
                          onNavigateToSchedule: onNavigateToSchedule,
                        ),
                      );
                    },
                    childCount: state.tasks.length + 1,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTask(context),
        backgroundColor: AppTheme.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class _GenerateButton extends StatelessWidget {
  final VoidCallback? onNavigateToSchedule;
  const _GenerateButton({this.onNavigateToSchedule});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final pendingTasks = state.tasks.where((t) => !t.isCompleted).length;
    if (pendingTasks == 0) return const SizedBox.shrink();

    return ElevatedButton.icon(
      onPressed: state.isGenerating
          ? null
          : () async {
              await state.generateSchedule();
              if (context.mounted) {
                onNavigateToSchedule?.call();
              }
            },
      icon: state.isGenerating
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: Colors.white),
            )
          : const Icon(Icons.auto_awesome, size: 18),
      label: Text(state.isGenerating
          ? 'Generating schedule…'
          : 'Generate AI Schedule ($pendingTasks tasks)'),
    );
  }
}