import 'package:flutter/material.dart';
import '../shared/ams_screen.dart';
import '../../services/admin_service.dart';

class AdminDashboard extends StatefulWidget {
  final Future<void> Function(String route)? onNavigate;
  final VoidCallback? onLogout;
  const AdminDashboard({super.key, this.onNavigate, this.onLogout});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final api = AdminService();
  bool _isNavigating = false;
  late Future<List<int>> counts;

  @override
  void initState() {
    super.initState();
    counts = load();
  }

  Future<List<int>> load() async {
    try {
      final r = await Future.wait([
        api.getStudents(),
        api.getTeachers(),
        api.getLectureSessions(),
      ]).timeout(const Duration(seconds: 12));
      return r.map((x) => x.length).toList();
    } catch (_) {
      return [0, 0, 0];
    }
  }

  Future<void> _navigate(String route) async {
    if (_isNavigating) return;

    setState(() {
      _isNavigating = true;
    });

    try {
      await widget.onNavigate?.call(route);
    } finally {
      if (mounted) {
        setState(() {
          _isNavigating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: amsBg,
    appBar: AppBar(
      title: const Text('Admin Dashboard'),
      actions: [
        IconButton(
          tooltip: 'Log out',
          onPressed: widget.onLogout,
          icon: const Icon(Icons.logout),
        ),
        IconButton(
          onPressed: () => setState(() {
            counts = load();
          }),
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: FutureBuilder<List<int>>(
      future: counts,
      builder: (context, s) {
        final v = s.data;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (s.hasError)
              AmsCard(child: Text('Dashboard API error: ${s.error}')),
            Container(
              padding: const EdgeInsets.all(20),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [amsBlue, Color(0xFF4A9AF2)],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Manage your campus attendance',
                    style: TextStyle(color: Colors.white70),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Welcome to your Admin panel',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            AmsStatCard(
              label: 'Students',
              value: v == null
                  ? (s.hasError ? '!' : '0')
                  : '${v[0]}',
              icon: Icons.school_outlined,
            ),
            AmsStatCard(
              label: 'Teachers',
              value: v == null
                  ? (s.hasError ? '!' : '0')
                  : '${v[1]}',
              icon: Icons.co_present_outlined,
            ),
            AmsStatCard(
              label: 'Lecture sessions',
              value: v == null
                  ? (s.hasError ? '!' : '0')
                  : '${v[2]}',
              icon: Icons.menu_book_outlined,
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Quick actions',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: amsNavy,
                ),
              ),
            ),
            AmsActionTile(
              title: 'Manage students',
              subtitle: 'View student profiles',
              icon: Icons.groups_outlined,
              onTap: () => _navigate('manage_students'),
            ),
            AmsActionTile(
              title: 'Manage teachers',
              subtitle: 'View teacher profiles',
              icon: Icons.badge_outlined,
              onTap: () => _navigate('manage_teachers'),
            ),
            AmsActionTile(
              title: 'Manage subjects',
              subtitle: 'View subjects and semesters',
              icon: Icons.library_books_outlined,
              onTap: () => _navigate('manage_subjects'),
            ),
            AmsActionTile(
              title: 'Manage classrooms',
              subtitle: 'Add rooms and configure room details',
              icon: Icons.meeting_room_outlined,
              onTap: () => _navigate('manage_classrooms'),
            ),
            AmsActionTile(
              title: 'Manage departments',
              subtitle: 'Maintain department records',
              icon: Icons.account_balance_outlined,
              onTap: () => _navigate('manage_departments'),
            ),
            AmsActionTile(
              title: 'Manage courses',
              subtitle: 'Maintain courses and duration',
              icon: Icons.school_outlined,
              onTap: () => _navigate('manage_courses'),
            ),
            AmsActionTile(
              title: 'Lecture sessions',
              subtitle: 'Review all lecture sessions',
              icon: Icons.event_note_outlined,
              onTap: () => _navigate('admin_lecture_sessions'),
            ),
            AmsActionTile(
              title: 'Wi-Fi settings',
              subtitle: 'Configure authorized campus SSID',
              icon: Icons.wifi,
              onTap: () => _navigate('wifi_settings'),
            ),
          ],
        );
      },
    ),
  );
}