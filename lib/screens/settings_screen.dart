import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F8),
      body: Consumer<AppState>(
        builder: (context, state, _) {
          final prefs = state.prefs;
          return CustomScrollView(
            slivers: [
              const SliverAppBar(
                expandedHeight: 120,
                pinned: true,
                backgroundColor: AppTheme.primary,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: EdgeInsets.only(left: 20, bottom: 16),
                  title: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Preferences',
                          style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.w500)),
                      Text('Customize your scheduling style',
                          style: TextStyle(
                              fontSize: 12, color: AppTheme.primarySubtle)),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _SectionCard(
                      title: 'Working hours',
                      children: [
                        _HourPicker(
                          label: 'Start time',
                          value: prefs.workStartHour,
                          min: 5,
                          max: 12,
                          onChanged: (v) => state.updatePreferences(
                              prefs.copyWith(workStartHour: v)),
                        ),
                        const Divider(height: 1, color: Color(0xFFF0F0F0)),
                        _HourPicker(
                          label: 'End time',
                          value: prefs.workEndHour,
                          min: 13,
                          max: 22,
                          onChanged: (v) => state.updatePreferences(
                              prefs.copyWith(workEndHour: v)),
                        ),
                      ],
                    ),
                    _SectionCard(
                      title: 'Break settings',
                      children: [
                        _MinutePicker(
                          label: 'Break after',
                          subtitle: 'minutes of work',
                          value: prefs.breakIntervalMinutes,
                          options: const [60, 90, 120],
                          onChanged: (v) => state.updatePreferences(
                              prefs.copyWith(breakIntervalMinutes: v)),
                        ),
                        const Divider(height: 1, color: Color(0xFFF0F0F0)),
                        _MinutePicker(
                          label: 'Break duration',
                          subtitle: 'minutes',
                          value: prefs.breakDurationMinutes,
                          options: const [10, 15, 20],
                          onChanged: (v) => state.updatePreferences(
                              prefs.copyWith(breakDurationMinutes: v)),
                        ),
                      ],
                    ),
                    _SectionCard(
                      title: 'Notifications & sync',
                      children: [
                        _ToggleRow(
                          label: 'Task reminders',
                          value: prefs.remindersEnabled,
                          onChanged: (v) => state.updatePreferences(
                              prefs.copyWith(remindersEnabled: v)),
                        ),
                        const Divider(height: 1, color: Color(0xFFF0F0F0)),
                        _ToggleRow(
                          label: 'Calendar sync',
                          subtitle: 'Sync with device calendar',
                          value: prefs.calendarSyncEnabled,
                          onChanged: (v) => state.updatePreferences(
                              prefs.copyWith(calendarSyncEnabled: v)),
                        ),
                        const Divider(height: 1, color: Color(0xFFF0F0F0)),
                        _ToggleRow(
                          label: 'Cloud backup',
                          subtitle: 'Save schedules online',
                          value: prefs.cloudBackupEnabled,
                          onChanged: (v) => state.updatePreferences(
                              prefs.copyWith(cloudBackupEnabled: v)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // App info
                    Center(
                      child: Text(
                        'Schedule Generator v1.0 · Powered by Claude AI',
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey[400]),
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8, left: 2),
          child: Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Color(0xFF888888),
              letterSpacing: 0.8,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE8E8F0), width: 0.5),
          ),
          child: Column(children: children),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.label,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w400)),
                if (subtitle != null)
                  Text(subtitle!,
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF888888))),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppTheme.primary,
          ),
        ],
      ),
    );
  }
}

class _HourPicker extends StatelessWidget {
  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const _HourPicker({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  String _fmt(int h) {
    final ampm = h >= 12 ? 'PM' : 'AM';
    final display = h > 12 ? h - 12 : h;
    return '$display:00 $ampm';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
              child: Text(label, style: const TextStyle(fontSize: 14))),
          DropdownButton<int>(
            value: value,
            underline: const SizedBox(),
            style: const TextStyle(
                fontSize: 14,
                color: AppTheme.primary,
                fontWeight: FontWeight.w500),
            items: List.generate(max - min + 1, (i) => min + i)
                .map((h) =>
                    DropdownMenuItem(value: h, child: Text(_fmt(h))))
                .toList(),
            onChanged: (v) { if (v != null) onChanged(v); },
          ),
        ],
      ),
    );
  }
}

class _MinutePicker extends StatelessWidget {
  final String label;
  final String subtitle;
  final int value;
  final List<int> options;
  final ValueChanged<int> onChanged;

  const _MinutePicker({
    required this.label,
    required this.subtitle,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 14)),
                Text(subtitle,
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF888888))),
              ],
            ),
          ),
          DropdownButton<int>(
            value: value,
            underline: const SizedBox(),
            style: const TextStyle(
                fontSize: 14,
                color: AppTheme.primary,
                fontWeight: FontWeight.w500),
            items: options
                .map((m) =>
                    DropdownMenuItem(value: m, child: Text('$m min')))
                .toList(),
            onChanged: (v) { if (v != null) onChanged(v); },
          ),
        ],
      ),
    );
  }
}
