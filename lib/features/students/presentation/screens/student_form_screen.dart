import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/student.dart';
import '../providers/student_provider.dart';

class StudentFormScreen extends ConsumerStatefulWidget {
  final int? studentId;

  const StudentFormScreen({super.key, this.studentId});

  bool get isEditing => studentId != null;

  @override
  ConsumerState<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends ConsumerState<StudentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _courseController = TextEditingController();
  final _studentNumberController = TextEditingController();

  int _yearLevel = 1;
  bool _isLoadingInitial = false;
  bool _isSubmitting = false;
  String? _bannerError;
  Map<String, String> _fieldErrors = {};

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      _loadStudent();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _courseController.dispose();
    _studentNumberController.dispose();
    super.dispose();
  }

  Future<void> _loadStudent() async {
    final existing =
        ref.read(studentListProvider.notifier).findById(widget.studentId!);
    if (existing != null) {
      _populate(existing);
      return;
    }

    setState(() => _isLoadingInitial = true);
    try {
      final fetched =
          await ref.read(studentRepositoryProvider).getStudent(widget.studentId!);
      if (!mounted) return;
      _populate(fetched);
    } catch (e) {
      if (!mounted) return;
      setState(() => _bannerError = e.toString());
    } finally {
      if (mounted) setState(() => _isLoadingInitial = false);
    }
  }

  void _populate(Student student) {
    _nameController.text = student.name;
    _emailController.text = student.email;
    _courseController.text = student.course;
    _studentNumberController.text = student.studentNumber ?? '';
    setState(() {
      _yearLevel = student.yearLevel.clamp(1, 5);
    });
  }

  Future<void> _submit() async {
    setState(() {
      _bannerError = null;
      _fieldErrors = {};
    });

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      final notifier = ref.read(studentListProvider.notifier);
      if (widget.isEditing) {
        await notifier.updateStudent(
          id: widget.studentId!,
          name: _nameController.text,
          email: _emailController.text,
          course: _courseController.text,
          yearLevel: _yearLevel,
          studentNumber: _studentNumberController.text,
        );
      } else {
        await notifier.createStudent(
          name: _nameController.text,
          email: _emailController.text,
          course: _courseController.text,
          yearLevel: _yearLevel,
          studentNumber: _studentNumberController.text,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditing
                ? 'Student updated successfully.'
                : 'Student created successfully.',
          ),
        ),
      );
      context.pop(true);
    } on ValidationException catch (e) {
      if (!mounted) return;
      setState(() {
        _fieldErrors = e.fieldErrors;
        if (e.fieldErrors.isEmpty) {
          _bannerError = e.message;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _bannerError = e.toString());
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Student' : 'Add Student'),
      ),
      body: _isLoadingInitial
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_bannerError != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _bannerError!,
                          style: TextStyle(
                            color: theme.colorScheme.onErrorContainer,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Full Name',
                        border: const OutlineInputBorder(),
                        errorText: _fieldErrors['name'],
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Student name is required.'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: 'Email Address',
                        border: const OutlineInputBorder(),
                        errorText: _fieldErrors['email'],
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Email is required.';
                        }
                        if (!v.contains('@')) {
                          return 'Enter a valid email address.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _courseController,
                      decoration: InputDecoration(
                        labelText: 'Course (e.g., BS Computer Science)',
                        border: const OutlineInputBorder(),
                        errorText: _fieldErrors['course'],
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Course is required.';
                        }
                        if (v.trim().length > 100) {
                          return 'Course cannot exceed 100 characters.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<int>(
                      initialValue: _yearLevel,
                      decoration: InputDecoration(
                        labelText: 'Year Level',
                        border: const OutlineInputBorder(),
                        errorText: _fieldErrors['year_level'],
                      ),
                      items: const [
                        DropdownMenuItem(value: 1, child: Text('1st Year')),
                        DropdownMenuItem(value: 2, child: Text('2nd Year')),
                        DropdownMenuItem(value: 3, child: Text('3rd Year')),
                        DropdownMenuItem(value: 4, child: Text('4th Year')),
                        DropdownMenuItem(value: 5, child: Text('5th Year')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _yearLevel = value);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _studentNumberController,
                      decoration: InputDecoration(
                        labelText: 'Student Number (optional)',
                        border: const OutlineInputBorder(),
                        errorText: _fieldErrors['student_number'],
                      ),
                      validator: (v) {
                        if (v != null && v.trim().length > 50) {
                          return 'Student number cannot exceed 50 characters.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _isSubmitting ? null : _submit,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              widget.isEditing
                                  ? 'Update Student'
                                  : 'Create Student',
                            ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
