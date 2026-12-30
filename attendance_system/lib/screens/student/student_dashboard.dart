
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import '../../services/attendance_service.dart';
import '../../services/lecture_session_service.dart';
import '../shared/ams_screen.dart';

class StudentDashboard extends StatefulWidget {
  final Future<void> Function(String route)? onNavigate;
  final VoidCallback? onLogout;

  const StudentDashboard({
    super.key,
    this.onNavigate,
    this.onLogout,
  });

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  final AttendanceService _attendance = AttendanceService();
  final LectureSessionService _lectures = LectureSessionService();
  final Dio _dio = ApiClient.instance.dio;

  Map<String, dynamic>? _profile;

  double _percentage = 0;
  int _totalLectures = 0;
  int _activeLectures = 0;

  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final results = await Future.wait<dynamic>([
        _dio.get('/students/me'),
        _attendance.getMySummary(),
        _lectures.getActiveLectures(),
      ]);

      if (!mounted) return;

      final profileResponse = results[0] as Response;
      final profileData =
      Map<String, dynamic>.from(profileResponse.data);

      final summary = results[1];
      final activeList = results[2] as List;

      setState(() {
        _profile = profileData;
        _percentage = summary.percentage;
        _totalLectures = summary.totalLectures;
        _activeLectures = activeList.length;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = e is DioException
            ? (e.response?.data is Map
            ? (e.response?.data['detail']?.toString() ??
            e.message ??
            'Unable to load dashboard')
            : e.message ?? 'Unable to load dashboard')
            : e.toString();
      });
    }
  }

  bool get _faceRegistered {
    final value = _profile?['face_registered'];

    return value == true ||
        value == 1 ||
        value?.toString().toLowerCase() == 'true' ||
        value?.toString() == '1';
  }

  bool _isNavigating = false;

  Future<void> _navigate(String route) async {
    if (_isNavigating || widget.onNavigate == null) return;

    _isNavigating = true;

    try {
      await widget.onNavigate!(route);

      if (!mounted) return;

      if (route == 'face_registration') {
        await _loadDashboard();
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to open page: $e')),
      );
    } finally {
      _isNavigating = false;
    }
  }

  void _showProfile() {
    if (_profile == null) return;

    final p = _profile!;

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.account_circle, color: amsBlue),
              SizedBox(width: 8),
              Text('My Profile'),
            ],
          ),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _profileRow('Username', p['username']),
                  _profileRow('Full name', p['full_name']),
                  _profileRow('Email', p['email']),
                  _profileRow('Enrollment no.', p['enrollment_no']),
                  _profileRow('Contact', p['contact_number']),
                  _profileRow('Department', p['department_name']),
                  _profileRow('Course', p['course_name']),
                  _profileRow('Semester', p['semester']),
                  _profileRow('Division', p['division']),
                  _profileRow('Address', p['address']),
                  _profileRow('City', p['city']),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _profileRow(String label, dynamic value) {
    final text = value == null || value.toString().trim().isEmpty
        ? 'Not provided'
        : value.toString();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              label,
              style: const TextStyle(
                color: amsMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: amsNavy,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final username = _profile?['username']?.toString() ?? 'Student';

    return AmsScreen(
      title: 'Student Dashboard',
      actions: [
        IconButton(
          tooltip: 'My Profile',
          onPressed: _profile == null ? null : _showProfile,
          icon: const Icon(
            Icons.account_circle_outlined,
            color: amsNavy,
          ),
        ),
        IconButton(
          tooltip: 'Refresh',
          onPressed: _loading ? null : _loadDashboard,
          icon: const Icon(Icons.refresh, color: amsNavy),
        ),
        IconButton(
          tooltip: 'Logout',
          onPressed: widget.onLogout,
          icon: const Icon(Icons.logout, color: amsNavy),
        ),
      ],
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _loadDashboard,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    amsBlue,
                    Color(0xFF4A9AF2),
                  ],
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'STUDENT WORKSPACE',
                    style: TextStyle(
                      color: Colors.white70,
                      letterSpacing: 1.1,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Welcome, $username',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Join your active lecture after Wi-Fi and face verification.',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            Row(
              children: [
                Expanded(
                  child: _metric(
                    'Attendance',
                    '${_percentage.toStringAsFixed(1)}%',
                    Icons.pie_chart_outline,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _metric(
                    'Lectures',
                    '$_totalLectures',
                    Icons.menu_book_outlined,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _metric(
                    'Active',
                    '$_activeLectures',
                    Icons.sensors_outlined,
                  ),
                ),
              ],
            ),

            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  'Dashboard error: $_error',
                  style: const TextStyle(color: Colors.red),
                ),
              ),

            const Padding(
              padding: EdgeInsets.fromLTRB(2, 20, 2, 10),
              child: Text(
                'Attendance',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: amsNavy,
                ),
              ),
            ),

            _action(
              'Active lectures',
              'Choose the lecture you are attending',
              Icons.cast_for_education_outlined,
              'active_lectures',
            ),

            _action(
              'Mark attendance',
              'Verify campus Wi-Fi and your face',
              Icons.fact_check_outlined,
              'mark_attendance',
            ),

            _action(
              'Attendance history',
              'View lecture-wise attendance and status',
              Icons.history,
              'attendance_history',
            ),

            if (!_faceRegistered)
              _action(
                'Face registration',
                'Register your face to mark attendance',
                Icons.face_retouching_natural,
                'face_registration',
              ),
          ],
        ),
      ),
    );
  }

  Widget _metric(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: amsBlue, size: 20),
          const SizedBox(height: 10),
          FittedBox(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: amsNavy,
              ),
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: amsMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _action(
      String title,
      String subtitle,
      IconData icon,
      String route,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 5,
        ),
        leading: CircleAvatar(
          backgroundColor: amsBlue.withOpacity(.10),
          child: Icon(icon, color: amsBlue),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: amsNavy,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: amsMuted,
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _navigate(route),
      ),
    );
  }
}
