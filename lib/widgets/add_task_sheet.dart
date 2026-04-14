import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import 'priority_chip.dart';

class AddTaskSheet extends StatefulWidget {
  const AddTaskSheet({super.key});

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet> {
  final _nameCtrl = TextEditingController();
  final _durationCtrl = TextEditingController(text: '60');
  final _deadlineCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _priority = 'high';
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _durationCtrl.dispose();
    _deadlineCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a task name.')),
      );
      return;
    }
    final dur = int.tryParse(_durationCtrl.text) ?? 60;
    setState(() => _saving = true);
    await context.read<AppState>().addTask(
          name: name,
          durationMinutes: dur.clamp(5, 480),
          priority: _priority,
          deadline: _deadlineCtrl.text.trim(),
          notes: _notesCtrl.text.trim(),
        );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE0E0E0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Add new task',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 20),

          // Name
          TextField(
            controller: _nameCtrl,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Task name'),
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 12),

          // Duration + Deadline row
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _durationCtrl,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Duration (min)'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _deadlineCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Deadline (optional)'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Notes
          TextField(
            controller: _notesCtrl,
            decoration: const InputDecoration(labelText: 'Notes (optional)'),
          ),
          const SizedBox(height: 16),

          // Priority
          const Text(
            'Priority',
            style: TextStyle(fontSize: 13, color: Color(0xFF666666), fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Row(
            children: ['high', 'medium', 'low'].map((p) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: p == 'low' ? 0 : 8,
                  ),
                  child: PriorityChip(
                    priority: p,
                    isSelected: _priority == p,
                    onTap: () => setState(() => _priority = p),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          // Save button
          ElevatedButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : const Text('Add task'),
          ),
        ],
      ),
    );
  }
}
