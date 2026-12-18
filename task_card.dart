import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';
import '../pages/task_detail_page.dart';
import '../pages/edit_task_page.dart';

class TaskCard extends StatelessWidget {
  final Task task;

  const TaskCard({
    super.key,
    required this.task,
  });

  Future<void> _deleteTask(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Tugas'),
        content: Text(
          'Apakah tugas "${task.title}" ingin dihapus?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true && task.id != null && context.mounted) {
      await context.read<TaskProvider>().deleteTask(task.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 8,
        ),
        leading: Checkbox(
          value: task.isDone,
          activeColor: const Color(0xFF5B5FEF),
          onChanged: (_) {
            context.read<TaskProvider>().toggleTask(task);
          },
        ),
        title: Text(
          task.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            decoration: task.isDone
                ? TextDecoration.lineThrough
                : TextDecoration.none,
            color: task.isDone ? Colors.grey : Colors.black,
          ),
        ),
        subtitle: Text(
          '${task.course} • Tenggat: ${task.deadline}',
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'detail') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TaskDetailPage(task: task),
                ),
              );
            } else if (value == 'edit') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditTaskPage(task: task),
                ),
              );
            } else if (value == 'delete') {
              _deleteTask(context);
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: 'detail',
              child: Text('Detail'),
            ),
            PopupMenuItem(
              value: 'edit',
              child: Text('Edit'),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Text('Hapus'),
            ),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TaskDetailPage(task: task),
            ),
          );
        },
      ),
    );
  }
}
