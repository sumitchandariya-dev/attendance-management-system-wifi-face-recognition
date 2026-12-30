import 'package:flutter/material.dart';
import '../shared/ams_screen.dart';
import '../../services/lecture_session_service.dart';

class TeacherDashboard extends StatefulWidget {
  final Future<void> Function(String route)? onNavigate;
  final VoidCallback? onLogout;
  const TeacherDashboard({super.key, this.onNavigate, this.onLogout});

  @override
  State<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends State<TeacherDashboard> {
  final _api = LectureSessionService();
  late Future<int> _subjectCount;
  late Future<List<Map<String, dynamic>>> _active;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _subjectCount = _api.getTeacherSubjects().then((v) => v.length);
    _active = _api.getTeacherActiveSessions();
  }

  Future<void> _go(String route) async {
    await widget.onNavigate?.call(route);
    if (mounted) setState(_load);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: amsBg,
      appBar: AppBar(
        title: const Text(
          'Teacher Dashboard',
          style: TextStyle(fontWeight: FontWeight.w800, color: amsNavy),
        ),
        actions: [
          IconButton(
            onPressed: () => setState(_load),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _active,
        builder: (context, activeSnap) {
          return FutureBuilder<int>(
            future: _subjectCount,
            builder: (context, subjectSnap) {
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [amsBlue, Color(0xFF4A9AF2)],
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TEACHER WORKSPACE',
                          style: TextStyle(
                            color: Colors.white70,
                            letterSpacing: 1.1,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Manage your lectures',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Create sessions and manage student attendance.',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _metric(
                          'Assigned subjects',
                          subjectSnap.hasData ? '${subjectSnap.data}' : '—',
                          Icons.menu_book_outlined,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _metric(
                          'Active sessions',
                          activeSnap.hasData
                              ? '${activeSnap.data!.length}'
                              : '—',
                          Icons.timer_outlined,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Active Sessions',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: amsNavy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (activeSnap.connectionState == ConnectionState.waiting)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  if (activeSnap.hasError)
                    Text(
                      'Could not load active sessions: ${activeSnap.error}',
                      style: const TextStyle(color: Colors.red),
                    ),
                  if (activeSnap.hasData && activeSnap.data!.isEmpty)
                    const _EmptyActive(),
                  if (activeSnap.hasData)
                    ...activeSnap.data!.map(
                          (s) => _activeCard(s, () => _go('active_sessions')),
                    ),
                  const SizedBox(height: 14),
                  const Text(
                    'Teaching Tools',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: amsNavy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _action('My Subjects', 'Review your assigned subjects',
                      Icons.library_books_outlined, () => _go('my_subjects')),
                  _action(
                      'Create Lecture Session',
                      'Create a lecture and start attendance',
                      Icons.add_circle_outline,
                          () => _go('create_session')),
                  _action(
                      'Manual Attendance',
                      'Create and save attendance manually',
                      Icons.fact_check_outlined,
                          () => _go('manual_attendance')),
                  _action(
                      'Update Attendance',
                      'Enter a Session ID and correct statuses',
                      Icons.edit_calendar_outlined,
                          () => _go('update_attendance')),
                  _action(
                      'Attendance History',
                      'Review previous attendance sessions',
                      Icons.history,
                          () => _go('teacher_history')),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _metric(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: amsBlue),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: amsNavy,
            ),
          ),
          Text(label, style: const TextStyle(color: amsMuted, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _action(
      String title, String subtitle, IconData icon, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        leading: CircleAvatar(
          backgroundColor: amsBlue.withValues(alpha: .10),
          child: Icon(icon, color: amsBlue),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700, color: amsNavy),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: amsMuted),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  Widget _activeCard(Map<String, dynamic> s, VoidCallback tap) {
    final name = '${s['subject_name'] ?? 'Subject'} · ${s['room_name'] ?? 'Room'}';
    final seconds = int.tryParse('${s['remaining_seconds'] ?? 0}') ?? 0;
    final clock =
        '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
    return Card(
      color: Colors.white,
      child: ListTile(
        onTap: tap,
        leading: const Icon(Icons.play_circle_fill, color: Colors.green),
        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.w700, color: amsNavy),
        ),
        subtitle: Text('Session: ${s['session_id']}\n$clock remaining'),
        isThreeLine: true,
        trailing: const Chip(label: Text('Active')),
      ),
    );
  }
}

class _EmptyActive extends StatelessWidget {
  const _EmptyActive();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(12),
      child: Text(
        'No active lecture sessions right now.',
        style: TextStyle(color: amsMuted),
      ),
    );
  }
}