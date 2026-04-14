import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/schedule_block_card.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F8),
      body: Consumer<AppState>(
        builder: (context, state, _) {
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 120,
                pinned: true,
                backgroundColor: AppTheme.primary,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
                  title: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Today's Schedule",
                          style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.w500)),
                      Text(
                        DateFormat('EEEE, MMMM d').format(state.selectedDate),
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.primarySubtle),
                      ),
                    ],
                  ),
                  background: Container(color: AppTheme.primary),
                ),
                actions: [
                  if (state.hasSchedule)
                    IconButton(
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      tooltip: 'Regenerate',
                      onPressed: state.isGenerating
                          ? null
                          : () => state.generateSchedule(),
                    ),
                ],
              ),

              // Generating overlay
              if (state.isGenerating)
                SliverFillRemaining(
                  child: _GeneratingView(),
                )
              else if (state.generationState == GenerationState.error)
                SliverFillRemaining(
                  child: _ErrorView(
                    message: state.errorMessage ?? 'Unknown error.',
                    onRetry: () => state.generateSchedule(),
                  ),
                )
              else if (!state.hasSchedule)
                const SliverFillRemaining(child: _EmptyView())
              else ...[
                // Stats strip
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                    child: _StatsRow(state: state),
                  ),
                ),
                // AI badge
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.primarySurface,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.auto_awesome,
                                  size: 13, color: AppTheme.primary),
                              SizedBox(width: 5),
                              Text('AI-optimized schedule',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.primary,
                                      fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Schedule blocks
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        return ScheduleBlockCard(block: state.schedule[i])
                            .animate()
                            .fadeIn(duration: 250.ms, delay: (i * 50).ms)
                            .slideX(begin: 0.05, end: 0);
                      },
                      childCount: state.schedule.length,
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final AppState state;
  const _StatsRow({required this.state});

  @override
  Widget build(BuildContext context) {
    final focusHours =
        (state.totalFocusMinutes / 60).toStringAsFixed(1);

    return Row(
      children: [
        _StatCard(value: '${state.tasks.length}', label: 'Tasks'),
        const SizedBox(width: 10),
        _StatCard(value: '${focusHours}h', label: 'Focus'),
        const SizedBox(width: 10),
        _StatCard(value: '${state.breakCount}', label: 'Breaks'),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  const _StatCard({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE8E8F0), width: 0.5),
        ),
        child: Column(
          children: [
            Text(value,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w500, color: Color(0xFF1A1A2E))),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(fontSize: 12, color: Color(0xFF888888))),
          ],
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_today_outlined,
                size: 52, color: Colors.grey[300]),
            const SizedBox(height: 16),
            const Text('No schedule yet',
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF333333))),
            const SizedBox(height: 6),
            const Text(
              'Add tasks in the Tasks tab and tap "Generate AI Schedule"',
              style: TextStyle(fontSize: 14, color: Color(0xFF888888)),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _GeneratingView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppTheme.primary),
          SizedBox(height: 20),
          Text('AI is building your schedule…',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.primary)),
          SizedBox(height: 6),
          Text('Optimizing task order & breaks',
              style: TextStyle(fontSize: 14, color: Color(0xFF888888))),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 52, color: Colors.redAccent),
            const SizedBox(height: 16),
            Text(message,
                style: const TextStyle(fontSize: 14, color: Color(0xFF666666)),
                textAlign: TextAlign.center),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
