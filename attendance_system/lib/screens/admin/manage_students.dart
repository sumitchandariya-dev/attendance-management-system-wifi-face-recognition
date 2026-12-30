import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../services/admin_service.dart';
import '../shared/ams_screen.dart';

class ManageStudents extends StatefulWidget {
  const ManageStudents({super.key});

  @override
  State<ManageStudents> createState() => _ManageStudentsState();
}

class _ManageStudentsState extends State<ManageStudents> {
  final AdminService _api = AdminService();
  late Future<List<Map<String, dynamic>>> _studentsFuture;
  final TextEditingController _searchController = TextEditingController();

  bool _busy = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _studentsFuture = _api.getStudents();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _studentsFuture = _api.getStudents();
    });
  }

  String _value(Map<String, dynamic> row, String key) =>
      (row[key] ?? '').toString();

  String _studentName(Map<String, dynamic> student) =>
      '${_value(student, 'fname')} ${_value(student, 'lname')}'.trim();

  bool _isFaceRegistered(Map<String, dynamic> student) {
    final value = student['face_registered'];
    return value == true || value == 1 || value?.toString() == '1';
  }

  List<Map<String, dynamic>> _filterStudents(
      List<Map<String, dynamic>> students,
      ) {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return students;

    return students.where((student) {
      final searchableText = [
        _studentName(student),
        _value(student, 'enrollment_no'),
        _value(student, 'email'),
        _value(student, 'username'),
        _value(student, 'contact_number'),
      ].join(' ').toLowerCase();
      return searchableText.contains(query);
    }).toList();
  }

  String _errorText(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['detail'] != null) {
        final detail = data['detail'];
        if (detail is List) {
          return detail
              .map((e) => e is Map ? '${e['msg']}' : '$e')
              .join(', ');
        }
        return detail.toString();
      }
      return error.message ?? 'Network request failed';
    }
    return error.toString();
  }

  Future<List<List<Map<String, dynamic>>>> _loadStudentFormData() async {
    final results = await Future.wait([
      _api.list('/departments/'),
      _api.list('/courses/'),
    ]);
    return results;
  }

  Future<void> _addStudent() async {
    setState(() => _busy = true);

    late List<Map<String, dynamic>> departments;
    late List<Map<String, dynamic>> courses;

    try {
      final results = await _loadStudentFormData();
      departments = results[0];
      courses = results[1];
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Could not load departments/courses: ${_errorText(error)}',
            ),
          ),
        );
      }
      return;
    } finally {
      if (mounted) setState(() => _busy = false);
    }

    if (!mounted) return;

    final payload = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _StudentFormDialog(
        departments: departments,
        courses: courses,
      ),
    );

    if (payload == null || !mounted) return;

    setState(() => _busy = true);
    try {
      await _api.create('/students/admin-create', payload);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Student account and profile created successfully'),
        ),
      );
      _reload();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not add student: ${_errorText(error)}')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _editStudent(Map<String, dynamic> student) async {
    setState(() => _busy = true);

    late List<Map<String, dynamic>> departments;
    late List<Map<String, dynamic>> courses;

    try {
      final results = await _loadStudentFormData();
      departments = results[0];
      courses = results[1];
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Could not load departments/courses: ${_errorText(error)}',
            ),
          ),
        );
      }
      return;
    } finally {
      if (mounted) setState(() => _busy = false);
    }

    if (!mounted) return;

    final updatedData = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _StudentFormDialog(
        departments: departments,
        courses: courses,
        initialStudent: student,
      ),
    );

    if (updatedData == null || !mounted) return;

    final studentId = student['student_id'];
    if (studentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student ID is missing. Cannot update.')),
      );
      return;
    }

    setState(() => _busy = true);
    try {
      // Updates the existing student profile. It does not create a new login.
      await _api.update('/students/', studentId.toString(), updatedData);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student details updated successfully')),
      );
      _reload();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not update student: ${_errorText(error)}'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteStudent(Map<String, dynamic> student) async {
    final id = student['student_id'];
    final name = _studentName(student);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete student?'),
        content: Text('Delete $name and the linked login account?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await _api.delete('/students/', id.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Student and login account deleted')),
        );
        _reload();
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not delete student: ${_errorText(error)}'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _searchQuery = value),
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Search by name, enrollment number or email',
          prefixIcon: const Icon(Icons.search, color: amsMuted),
          suffixIcon: _searchQuery.isEmpty
              ? null
              : IconButton(
            tooltip: 'Clear search',
            onPressed: () {
              _searchController.clear();
              setState(() => _searchQuery = '');
            },
            icon: const Icon(Icons.close),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.blueGrey.shade100),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: amsBlue, width: 1.5),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AmsScreen(
      title: 'Manage Students',
      actions: [
        IconButton(
          tooltip: 'Refresh students',
          onPressed: _busy ? null : _reload,
          icon: const Icon(Icons.refresh),
        ),
      ],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _busy ? null : _addStudent,
        backgroundColor: amsBlue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add New Student'),
      ),
      child: Column(
        children: [
          if (_busy) const LinearProgressIndicator(minHeight: 2),
          _buildSearchField(),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _studentsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.cloud_off,
                            size: 42,
                            color: Colors.redAccent,
                          ),
                          const SizedBox(height: 10),
                          const Text('Could not load students'),
                          Text(
                            _errorText(snapshot.error!),
                            textAlign: TextAlign.center,
                          ),
                          TextButton(
                            onPressed: _reload,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final allStudents = snapshot.data ?? [];
                if (allStudents.isEmpty) {
                  return const AmsEmptyState(
                    title: 'No students found',
                    message:
                    'Tap Add New Student to create a student login and profile.',
                  );
                }

                final students = _filterStudents(allStudents);
                if (students.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.search_off,
                            size: 44,
                            color: amsMuted,
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'No matching students',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: amsNavy,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Try another name, enrollment number or email.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: amsMuted),
                          ),
                          TextButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            child: const Text('Clear search'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => _reload(),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                    itemCount: students.length,
                    itemBuilder: (context, index) {
                      final student = students[index];
                      final name = _studentName(student);
                      final faceRegistered = _isFaceRegistered(student);

                      return AmsCard(
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: amsBlue.withOpacity(.1),
                            child: const Icon(
                              Icons.school_outlined,
                              color: amsBlue,
                            ),
                          ),
                          title: Text(
                            name.isEmpty ? 'Student' : name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: amsNavy,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Text(
                              'Enrollment: ${_value(student, 'enrollment_no')}\n'
                                  'Email: ${_value(student, 'email').isEmpty ? 'Not provided' : _value(student, 'email')}\n'
                                  'Face: ${faceRegistered ? 'Registered' : 'Pending'}',
                            ),
                          ),
                          isThreeLine: true,
                          trailing: PopupMenuButton<String>(
                            tooltip: 'Student actions',
                            onSelected: (value) {
                              if (value == 'edit') _editStudent(student);
                              if (value == 'delete') _deleteStudent(student);
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit_outlined, size: 20),
                                    SizedBox(width: 10),
                                    Text('Edit'),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.delete_outline,
                                      color: Colors.red,
                                      size: 20,
                                    ),
                                    SizedBox(width: 10),
                                    Text('Delete'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StudentFormDialog extends StatefulWidget {
  const _StudentFormDialog({
    required this.departments,
    required this.courses,
    this.initialStudent,
  });

  final List<Map<String, dynamic>> departments;
  final List<Map<String, dynamic>> courses;
  final Map<String, dynamic>? initialStudent;

  bool get isEditing => initialStudent != null;

  @override
  State<_StudentFormDialog> createState() => _StudentFormDialogState();
}

class _StudentFormDialogState extends State<_StudentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _controllers;

  int? _departmentId;
  int? _courseId;

  String _initialValue(String key) =>
      (widget.initialStudent?[key] ?? '').toString();

  @override
  void initState() {
    super.initState();

    final student = widget.initialStudent;
    _controllers = {
      'username': TextEditingController(text: _initialValue('username')),
      'email': TextEditingController(text: _initialValue('email')),
      'password': TextEditingController(),
      'enrollment_no':
      TextEditingController(text: _initialValue('enrollment_no')),
      'fname': TextEditingController(text: _initialValue('fname')),
      'lname': TextEditingController(text: _initialValue('lname')),
      'semester': TextEditingController(text: _initialValue('semester')),
      'division': TextEditingController(text: _initialValue('division')),
      'address': TextEditingController(text: _initialValue('address')),
      'city': TextEditingController(text: _initialValue('city')),
      'contact_number':
      TextEditingController(text: _initialValue('contact_number')),
    };

    _departmentId = int.tryParse('${student?['department_id'] ?? ''}');
    _courseId = int.tryParse('${student?['course_id'] ?? ''}');

    // Avoid retaining IDs that are not present in the dropdown data.
    if (_departmentId != null &&
        !widget.departments.any(
              (item) =>
          int.tryParse('${item['department_id']}') == _departmentId,
        )) {
      _departmentId = null;
    }
    if (_courseId != null &&
        !widget.courses.any(
              (item) => int.tryParse('${item['course_id']}') == _courseId,
        )) {
      _courseId = null;
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  List<Map<String, dynamic>> get _availableCourses {
    return widget.courses.where((course) {
      if (_departmentId == null) return true;
      return int.tryParse('${course['department_id']}') == _departmentId;
    }).toList();
  }

  InputDecoration _decoration(String label) => InputDecoration(
    labelText: label,
    filled: true,
    fillColor: amsBg,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
  );

  Widget _textField(
      String key,
      String label, {
        bool required = true,
        TextInputType type = TextInputType.text,
        bool obscure = false,
        bool validateEmail = false,
        bool validatePassword = false,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: _controllers[key],
        keyboardType: type,
        obscureText: obscure,
        decoration: _decoration(label),
        validator: (value) {
          final text = (value ?? '').trim();
          if (required && text.isEmpty) return '$label is required';
          if (validatePassword && text.length < 8) {
            return 'Password must be at least 8 characters';
          }
          if (key == 'semester') {
            final semester = int.tryParse(text);
            if (semester == null || semester < 1) {
              return 'Enter a valid semester';
            }
          }
          if (validateEmail &&
              text.isNotEmpty &&
              !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
            return 'Enter a valid email address';
          }
          return null;
        },
      ),
    );
  }

  Widget _departmentDropdown() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<int>(
        value: _departmentId,
        isExpanded: true,
        decoration: _decoration('Department'),
        items: widget.departments.map((department) {
          final id = int.tryParse('${department['department_id']}');
          return DropdownMenuItem<int>(
            value: id,
            child: Text(
              '${department['department_name'] ?? 'Department'}',
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).where((item) => item.value != null).toList(),
        onChanged: (value) => setState(() {
          _departmentId = value;
          _courseId = null;
        }),
        validator: (value) => value == null ? 'Select department' : null,
      ),
    );
  }

  Widget _courseDropdown() {
    final validCourseId = _availableCourses.any(
          (course) => int.tryParse('${course['course_id']}') == _courseId,
    )
        ? _courseId
        : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<int>(
        key: ValueKey('course_$_departmentId'),
        value: validCourseId,
        isExpanded: true,
        decoration: _decoration('Course'),
        items: _availableCourses.map((course) {
          final id = int.tryParse('${course['course_id']}');
          return DropdownMenuItem<int>(
            value: id,
            child: Text(
              '${course['course_name'] ?? 'Course'}',
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).where((item) => item.value != null).toList(),
        onChanged: _departmentId == null
            ? null
            : (value) => setState(() => _courseId = value),
        validator: (value) => value == null ? 'Select course' : null,
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final semester = int.tryParse(_controllers['semester']!.text.trim());
    if (semester == null || semester < 1) {
      return;
    }

    final data = <String, dynamic>{
      'enrollment_no': _controllers['enrollment_no']!.text.trim(),
      'fname': _controllers['fname']!.text.trim(),
      'lname': _controllers['lname']!.text.trim(),
      'department_id': _departmentId,
      'course_id': _courseId,
      'semester': semester,
      'division': _controllers['division']!.text.trim(),
      'address': _controllers['address']!.text.trim(),
      'city': _controllers['city']!.text.trim(),
      'contact_number': _controllers['contact_number']!.text.trim(),
    };

    if (!widget.isEditing) {
      data.addAll({
        'username': _controllers['username']!.text.trim(),
        'email': _controllers['email']!.text.trim(),
        'password': _controllers['password']!.text,
      });
    }

    Navigator.pop(context, data);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.isEditing ? 'Edit Student' : 'Add New Student'),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!widget.isEditing) ...[
                  _textField('username', 'Username'),
                  _textField(
                    'email',
                    'Email',
                    type: TextInputType.emailAddress,
                    validateEmail: true,
                  ),
                  _textField(
                    'password',
                    'Password',
                    obscure: true,
                    validatePassword: true,
                  ),
                ],
                _textField('enrollment_no', 'Enrollment Number'),
                _textField('fname', 'First Name'),
                _textField('lname', 'Last Name'),
                _departmentDropdown(),
                _courseDropdown(),
                _textField(
                  'semester',
                  'Semester',
                  type: TextInputType.number,
                ),
                _textField('division', 'Division', required: false),
                _textField('address', 'Address', required: false),
                _textField('city', 'City', required: false),
                _textField(
                  'contact_number',
                  'Contact Number',
                  required: false,
                  type: TextInputType.phone,
                ),
                if (!widget.isEditing)
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Face registration will be completed by the student after login.',
                      style: TextStyle(color: amsMuted, fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.isEditing ? 'Update' : 'Save'),
        ),
      ],
    );
  }
}
