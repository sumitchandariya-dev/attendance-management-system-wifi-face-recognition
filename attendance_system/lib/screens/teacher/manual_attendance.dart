import 'package:flutter/material.dart';

import '../../models/subject_model.dart';
import '../../services/lecture_session_service.dart';
import '../../services/attendance_service.dart';
import '../shared/ams_screen.dart';

class ManualAttendance extends StatefulWidget {
  const ManualAttendance({super.key});
  @override
  State<ManualAttendance> createState() => _ManualAttendanceState();
}

class _ManualAttendanceState extends State<ManualAttendance> {
  final _api = LectureSessionService();
  late Future<List<SubjectModel>> _subjects;
  late Future<List<Map<String, dynamic>>> _rooms;
  int? _subjectId, _roomId;
  String? _sessionId;
  List<Map<String, dynamic>> _students = [];
  bool _busy = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _subjects = _api.getTeacherSubjects();
    _rooms = _api.getTeacherClassrooms();
  }

  Future<void> _create() async {
    if (_subjectId == null || _roomId == null) {
      setState(() => _error = 'Select a subject and classroom.');
      return;
    }
    setState(() => _busy = true);
    try {
      final r = await _api.createManualLecture(
        subjectId: _subjectId!,
        classroomId: _roomId!,
      );
      final sess = Map<String, dynamic>.from(r['session']);
      final id = '${sess['session_id']}';
      final data = await AttendanceService().getManualAttendance(id);
      setState(() => _sessionId = id);
      _students = List<Map<String, dynamic>>.from(data['students'] ?? [])
          .map((student) => {
                ...student,
                'status': student['status'] ?? 'PRESENT',
              })
          .toList();
      if (_students.isEmpty)
        setState(() => _error = 'No eligible students found.');
    } catch (e) {
      setState(() => _error = 'Could not create manual attendance: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _setStatus(int i, String status) {
    setState(() => _students[i]['status'] = status);
  }

  Future<void> _save() async {
    if (_students.any((s) => s['status'] == null)) {
      setState(
        () => _error = 'Mark every student Present or Absent before saving.',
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
              'remarks': 'Teacher manual attendance',
            },
          )
          .toList();
      final r = await AttendanceService().saveManualAttendance(
        sessionId: _sessionId!,
        students: items,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(r['message'] ?? 'Attendance saved')),
      );
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      setState(() => _error = 'Could not save attendance: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AmsScreen(
    title: 'Manual Attendance',
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Create Manual Attendance',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: amsNavy,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Select a subject and classroom, then mark every student Present or Absent.',
          style: TextStyle(color: amsMuted),
        ),
        const SizedBox(height: 18),
        if (_sessionId == null) ...[
          FutureBuilder<List<SubjectModel>>(
            future: _subjects,
            builder: (c, s) {
              if (!s.hasData) return const LinearProgressIndicator();
              return DropdownButtonFormField<int>(
                value: _subjectId,
                decoration: const InputDecoration(
                  labelText: 'Subject',
                  border: OutlineInputBorder(),
                ),
                items: s.data!
                    .map(
                      (x) => DropdownMenuItem(
                        value: x.subjectId,
                        child: Text('${x.subjectName} · Sem ${x.semester}'),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _subjectId = v),
              );
            },
          ),
          const SizedBox(height: 12),
          FutureBuilder<List<Map<String, dynamic>>>(
            future: _rooms,
            builder: (c, s) {
              if (!s.hasData) return const LinearProgressIndicator();
              return DropdownButtonFormField<int>(
                value: _roomId,
                decoration: const InputDecoration(
                  labelText: 'Classroom',
                  border: OutlineInputBorder(),
                ),
                items: s.data!
                    .map(
                      (x) => DropdownMenuItem(
                        value: int.tryParse('${x['classroom_id']}'),
                        child: Text(
                          '${x['room_name']} · ${x['building_name']}',
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _roomId = v),
              );
            },
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _create,
            child: const Text('Load Students'),
          ),
        ] else ...[
          Text(
            'Session ID: $_sessionId',
            style: const TextStyle(fontWeight: FontWeight.w700, color: amsNavy),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${_students.length} Students',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              TextButton(
                onPressed: () => setState(
                  () => _students = [
                    for (final s in _students) {...s, 'status': 'PRESENT'},
                  ],
                ),
                child: const Text('Mark All Present'),
              ),
            ],
          ),
          ..._students.asMap().entries.map((entry) {
            final i = entry.key, s = entry.value;
            final name = '${s['fname'] ?? ''} ${s['lname'] ?? ''}'.trim();
            final status = s['status']?.toString().toUpperCase();
            return Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: amsNavy,
                      ),
                    ),
                    Text(
                      'Enrollment: ${s['enrollment_no'] ?? '—'}',
                      style: const TextStyle(color: amsMuted),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: 'PRESENT',
                          label: Text('Present'),
                          icon: Icon(Icons.check),
                        ),
                        ButtonSegment(
                          value: 'ABSENT',
                          label: Text('Absent'),
                          icon: Icon(Icons.close),
                        ),
                      ],
                        selected: {status == 'ABSENT' ? 'ABSENT' : 'PRESENT'},
                      onSelectionChanged: (v) => _setStatus(i, v.first),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _busy ? null : _save,
            icon: const Icon(Icons.save),
            label: const Text('Save Attendance'),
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
