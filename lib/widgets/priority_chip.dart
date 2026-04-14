import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PriorityChip extends StatelessWidget {
  final String priority;
  final bool isSelected;
  final VoidCallback onTap;

  const PriorityChip({
    super.key,
    required this.priority,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.priorityColor(priority);
    final surface = AppTheme.prioritySurface(priority);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? surface : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? color : const Color(0xFFE0E0E0),
            width: isSelected ? 1.5 : 0.5,
          ),
        ),
        child: Text(
          priority[0].toUpperCase() + priority.substring(1),
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isSelected ? color : const Color(0xFF888888),
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
