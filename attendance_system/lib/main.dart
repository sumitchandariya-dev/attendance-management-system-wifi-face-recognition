import 'package:flutter/material.dart';

import 'screens/login_screen.dart';
import 'screens/admin/admin_dashboard.dart';
import 'screens/admin/manage_students.dart';
import 'screens/admin/manage_teachers.dart';
import 'screens/admin/manage_subjects.dart';
import 'screens/admin/manage_classrooms.dart';
import 'screens/admin/manage_departments.dart';
import 'screens/admin/manage_courses.dart';
import 'screens/admin/lecture_sessions.dart';
import 'screens/admin/wifi_settings.dart';
import 'screens/teacher/teacher_dashboard.dart';
import 'screens/teacher/my_subjects.dart';
import 'screens/teacher/create_session.dart';
import 'screens/teacher/manual_attendance.dart';
import 'screens/teacher/session_details.dart';
import 'screens/teacher/active_sessions.dart';
import 'screens/teacher/update_attendance.dart';
import 'screens/teacher/teacher_history.dart';
import 'screens/student/student_dashboard.dart';
import 'screens/student/active_lectures.dart';
import 'screens/student/attendance_history.dart';
import 'screens/student/face_registration.dart';
import 'screens/student/mark_attendance.dart';
import 'screens/student/registration_screen.dart';
import 'services/auth_service.dart';
import 'models/login_response.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AttendanceSystemApp());
}

class AttendanceSystemApp extends StatelessWidget {
  const AttendanceSystemApp({super.key});

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF1769AA);
    return MaterialApp(
      title: 'Attendance Management System',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: blue),
        scaffoldBackgroundColor: const Color(0xFFF4F8FC),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF142D4E),
          elevation: 0,
          centerTitle: false,
        ),
      ),
      home: const AppEntry(),
    );
  }
}

class AppEntry extends StatefulWidget {
  const AppEntry({super.key});

  @override
  State<AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<AppEntry> {
  final AuthService _auth = AuthService();
  bool _loadingSession = true;
  Widget? _dashboard;

  @override
  void initState() {
    super.initState();
    _tryRestoreSession();
  }

  Future<void> _tryRestoreSession() async {
    try {
      final session = await _auth.restoreSession();
      if (session != null && mounted) {
        final role = session.roleName.trim().toLowerCase();
        _dashboard = _buildDashboardForRole(role, session.roleId);
      }
    } catch (_) {
    } finally {
      if (mounted) {
        setState(() {
          _loadingSession = false;
        });
      }
    }
  }

  Widget _buildDashboardForRole(String role, int roleId) {
    if (role == 'admin' || roleId == 1) {
      return AdminDashboard(onNavigate: _openPage, onLogout: _logout);
    } else if (role == 'teacher' || roleId == 2) {
      return TeacherDashboard(onNavigate: _openPage, onLogout: _logout);
    } else if (role == 'student' || roleId == 3) {
      return StudentDashboard(onNavigate: _openPage, onLogout: _logout);
    } else {
      throw Exception('Unsupported user role: $role');
    }
  }

  Future<void> _login(String username, String password) async {
    final LoginResponse result = await _auth.login(
      username: username,
      password: password,
    );

    if (!mounted) return;
    final role = result.roleName.trim().toLowerCase();
    final dashboard = _buildDashboardForRole(role, result.roleId);

    // Swap the screen inside AppEntry instead of replacing its route.
    // AppEntry must stay mounted because _openPage and _logout use its context.
    setState(() {
      _dashboard = dashboard;
    });
  }

  Future<void> _logout() async {
    await _auth.logout();
    if (!mounted) return;
    // Close any pages opened above the dashboard, then show the login screen.
    Navigator.of(context).popUntil((route) => route.isFirst);
    setState(() {
      _dashboard = null;
    });
  }

  Future<void> _openPage(String route) async {
    final Map<String, Widget Function()> pages = {
      'manage_students': () => const ManageStudents(),
      'manage_teachers': () => const ManageTeachers(),
      'manage_subjects': () => const ManageSubjects(),
      'manage_classrooms': () => const ManageClassrooms(),
      'manage_departments': () => const ManageDepartments(),
      'manage_courses': () => const ManageCourses(),
      'admin_lecture_sessions': () => const AdminLectureSessions(),
      'wifi_settings': () => const WifiSettings(),
      'my_subjects': () => const MySubjects(),
      'create_session': () => const CreateSession(),
      'manual_attendance': () => const ManualAttendance(),
      'update_attendance': () => const UpdateAttendance(),
      'teacher_history': () => const TeacherHistory(),
      'active_sessions': () => const ActiveSessions(),
      'session_details': () => const SessionDetails(),
      'active_lectures': () => const ActiveLectures(),
      'attendance_history': () => const AttendanceHistory(),
      'face_registration': () => const FaceRegistration(),
      'mark_attendance': () => const MarkAttendance(),
      'student_registration': () => const StudentRegistrationScreen(),
    };

    final builder = pages[route];

    if (builder == null) {
      debugPrint('Navigation route not found: $route');
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => builder()),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingSession) {
      return const Scaffold(
        backgroundColor: Color(0xFFF4F8FC),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return _dashboard ?? LoginScreen(onLogin: _login);
  }
}