
import 'package:flutter/material.dart';
import '../../services/attendance_service.dart';
import '../shared/ams_screen.dart';

class TeacherHistory extends StatelessWidget {
  const TeacherHistory({super.key});

  @override
  Widget build(BuildContext context) {
    return AmsScreen(
      title: 'Attendance History',
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: AttendanceService().getTeacherHistory(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Could not load history: ${snapshot.error}',
              ),
            );
          }

          final rows = snapshot.data ?? [];

          if (rows.isEmpty) {
            return const Center(
              child: Text('No attendance history found.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: rows.length,
            itemBuilder: (context, index) {
              final r = rows[index];

              final rawType =
                  '${r['session_type'] ?? 'REGULAR'}'
                      .toUpperCase()
                      .split('.')
                      .last;

              final typeLabel =
              rawType == 'MANUAL' ? 'MANUAL' : 'REGULAR';

              final isManual = typeLabel == 'MANUAL';

              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 14),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue.shade50,
                    child: const Icon(
                      Icons.history,
                      color: Colors.blue,
                    ),
                  ),
                  title: Text(
                    '${r['subject_name'] ?? 'Subject'} · '
                        '${r['room_name'] ?? 'Room'}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Session: ${r['session_id'] ?? '-'}'),
                        Text('Date: ${r['session_date'] ?? '-'}'),
                        Text('Present: ${r['present'] ?? 0}   '
                            'Absent: ${r['absent'] ?? 0}'),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: isManual
                                ? Colors.orange.shade50
                                : Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            typeLabel,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isManual
                                  ? Colors.deepOrange
                                  : Colors.blue.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  trailing: Text(
                    '${r['total_students'] ?? 0} total',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
