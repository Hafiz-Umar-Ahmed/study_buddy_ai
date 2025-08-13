import 'package:flutter/material.dart';
import 'package:study_buddy_ai/models/module.dart';

Widget moduleCard(Module module) {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.2),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Module Name
        Text(
          module.title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),

        // Module Type
        Row(
          children: [
            const Icon(Icons.category, size: 18, color: Colors.grey),
            const SizedBox(width: 8),
            Text(
              moduleTypeToString(module.type),
              style: const TextStyle(fontSize: 14, color: Colors.black54),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Start Day + Duration
        Row(
          children: [
            const Icon(Icons.calendar_today, size: 18, color: Colors.grey),
            const SizedBox(width: 8),
            Text(
              'Starts: ${_formatDate(module.startDate)}',
              style: const TextStyle(fontSize: 14),
            ),
            const Spacer(),
            Text(
              '${module.durationInDays} days',
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Progress (Complete/Total)
        LinearProgressIndicator(
          value: module.totalTasks == 0
              ? 0
              : module.completedTasks / module.totalTasks,
          backgroundColor: Colors.grey[200],
          color: Colors.blue,
          minHeight: 8,
        ),
        const SizedBox(height: 6),
        Text(
          '${module.completedTasks} / ${module.totalTasks} tasks completed',
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ],
    ),
  );
}

String _formatDate(DateTime date) {
  return "${date.day}/${date.month}/${date.year}";
}
