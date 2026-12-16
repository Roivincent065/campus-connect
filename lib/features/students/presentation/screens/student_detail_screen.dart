import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/student.dart';
import '../providers/student_provider.dart';

class StudentDetailScreen extends ConsumerStatefulWidget {
  final int studentId;

  const StudentDetailScreen({super.key, required this.studentId});

  @override
  ConsumerState<StudentDetailScreen> createState() => _StudentDetailScreenState();
}

class _StudentDetailScreenState extends ConsumerState<StudentDetailScreen> {
  Student? _student;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStudent();
  }

  Future<void> _loadStudent() async {
    final cached =
        ref.read(studentListProvider.notifier).findById(widget.studentId);
    if (cached != null) {
      setState(() {
        _student = cached;
        _isLoading = false;
      });
    }

    try {
      final fresh =
          await ref.read(studentRepositoryProvider).getStudent(widget.studentId);
      if (!mounted) return;
      setState(() {
        _student = fresh;
        _isLoading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        if (_student == null) _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _confirmDelete() async {
    final student = _student;
    if (student == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Student'),
        content: Text('Are you sure you want to delete "${student.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await ref.read(studentListProvider.notifier).deleteStudent(student.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Deleted "${student.name}".')),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete student: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final listStudent = ref.watch(studentListProvider).students.where(
          (s) => s.id == widget.studentId,
        );
    final student = listStudent.isNotEmpty ? listStudent.first : _student;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Details'),
        actions: [
          if (student != null) ...[
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit',
              onPressed: () async {
                final updated =
                    await context.push<bool>('/students/${student.id}/edit');
                if (updated == true) {
                  _loadStudent();
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete',
              onPressed: _confirmDelete,
            ),
          ],
        ],
      ),
      body: _buildBody(student, theme),
    );
  }

  Widget _buildBody(Student? student, ThemeData theme) {
    if (_isLoading && student == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null && student == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadStudent,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (student == null) {
      return const Center(child: Text('Student not found.'));
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: CircleAvatar(
            radius: 40,
            backgroundColor: theme.colorScheme.primaryContainer,
            child: Text(
              student.name.isNotEmpty ? student.name[0].toUpperCase() : '?',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            student.name,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: Text(
            '${student.course} • Year ${student.yearLevel}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade600,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.email_outlined),
                title: const Text('Email'),
                subtitle: Text(student.email),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.school_outlined),
                title: const Text('Course'),
                subtitle: Text(student.course),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.stairs_outlined),
                title: const Text('Year Level'),
                subtitle: Text('Year ${student.yearLevel}'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.badge_outlined),
                title: const Text('Student Number'),
                subtitle: Text(student.studentNumber ?? 'Not assigned'),
              ),
              if (student.createdAt != null) ...[
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.calendar_today_outlined),
                  title: const Text('Created'),
                  subtitle: Text(DateFormat.yMMMd().add_jm().format(student.createdAt!)),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
