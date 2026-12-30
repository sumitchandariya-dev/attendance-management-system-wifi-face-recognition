import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

import '../../services/attendance_service.dart';
import '../shared/ams_screen.dart';

class UpdateAttendance extends StatefulWidget {
  const UpdateAttendance({super.key});
  @override
  State<UpdateAttendance> createState() => _UpdateAttendanceState();
}

class _UpdateAttendanceState extends State<UpdateAttendance> {
  final _id = TextEditingController();
  List<Map<String, dynamic>> _students = [];
  bool _loaded = false, _busy = false;
  String? _error;

  String _apiError(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['detail'] != null) {
        return data['detail'].toString();
      }
      if (data is String && data.isNotEmpty) return data;
      return error.message ?? 'Network request failed.';
    }
    return error.toString();
  }

  @override
  void dispose() {
    _id.dispose();
    super.dispose();
  }

  Future<void> _fetch() async {
    if (_id.text.trim().isEmpty) {
      setState(() => _error = 'Enter a Session ID.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _loaded = false;
      _students = [];
    });
    try {
      final r = await AttendanceService().getManualAttendance(_id.text.trim());
      final fetched = List<Map<String, dynamic>>.from(r['students'] ?? []);
      final normalized = fetched.map((student) {
        final raw = '${student['status'] ?? ''}'
            .toUpperCase()
            .split('.')
            .last;
        final status = raw.endsWith('ABSENT')
            ? 'ABSENT'
            : (raw.endsWith('PRESENT') ? 'PRESENT' : null);
        return <String, dynamic>{...student, 'status': status};
      }).toList();

      setState(() {
        _students = normalized;
        _loaded = true;
        _error = _students.isEmpty
            ? 'No students found for this session.'
            : null;
      });
    } catch (e) {
      setState(() => _error = 'Could not fetch attendance: ${_apiError(e)}');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _set(int i, String status) =>
      setState(() => _students[i]['status'] = status);
  Future<void> _update() async {
    if (_students.any((s) =>
        s['status'] != 'PRESENT' && s['status'] != 'ABSENT')) {
      setState(
        () => _error = 'Every student must have a Present or Absent status.',
      );
      return;
    }
    setState(() => _busy = true);
    try {
      final items = _students
          .map(
            (s) => {
              'student_id': s['student_id'],
              'status': '${s['status']}'.toUpperCase(),
              'remarks': s['remarks'] ?? 'Updated by teacher',
            },
          )
          .toList();
      final r = await AttendanceService().updateManualAttendanceBatch(
        sessionId: _id.text.trim(),
        students: items,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(r['message'] ?? 'Attendance updated successfully'),
        ),
      );
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      setState(() => _error = 'Could not update attendance: ${_apiError(e)}');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AmsScreen(
    title: 'Update Attendance',
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Update Existing Attendance',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          'Enter the Session ID to fetch students and their saved Present / Absent status.',
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _id,
          decoration: const InputDecoration(
            labelText: 'Session ID',
            prefixIcon: Icon(Icons.tag),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: _busy ? null : _fetch,
          icon: const Icon(Icons.search),
          label: const Text('Fetch Students'),
        ),
        if (_loaded) ...[
          const SizedBox(height: 16),
          ..._students.asMap().entries.map((e) {
            final i = e.key, s = e.value;
            final selected = s['status'] as String?;
            return Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${s['fname'] ?? ''} ${s['lname'] ?? ''}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text('Enrollment: ${s['enrollment_no'] ?? '—'}'),
                    const SizedBox(height: 8),
                    if (selected == null)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Text(
                          'No saved attendance — choose Present or Absent.',
                          style: TextStyle(color: Colors.deepOrange),
                        ),
                      ),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'PRESENT', label: Text('Present')),
                        ButtonSegment(value: 'ABSENT', label: Text('Absent')),
                      ],
                      selected: selected == null ? const <String>{} : {selected},
                      emptySelectionAllowed: true,
                      onSelectionChanged: (v) => _set(i, v.first),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _busy ? null : _update,
            icon: const Icon(Icons.save),
            label: const Text('Update Attendance'),
          ),
        ],
        if (_busy)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(_error!, style: const TextStyle(color: Colors.red)),
          ),
      ],
    ),
  );
}
