import 'package:flutter/material.dart';

import '../../services/attendance_service.dart';
import '../shared/ams_screen.dart';
import '../shared/role_home.dart';

class AttendanceHistory extends StatefulWidget {
  const AttendanceHistory({super.key});

  @override
  State<AttendanceHistory> createState() => _AttendanceHistoryState();
}

class _AttendanceHistoryState extends State<AttendanceHistory> {
  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  void _loadHistory() {
    _future = AttendanceService().getMyHistory();
  }

  void _refresh() {
    setState(_loadHistory);
  }

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Attendance History',
      description: 'Your lecture-wise attendance records.',
      icon: Icons.history,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh'),
          ),
        ),
        FutureBuilder<dynamic>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return AmsCard(
                child: Text('Unable to load history: ${snapshot.error}'),
              );
            }

            final rows = snapshot.data ?? [];
            if (rows.isEmpty) {
              return const AmsEmptyState(
                title: 'No attendance records',
                message:
                    'Your attendance history will appear here when records exist.',
              );
            }

            return Column(
              children: rows.map<Widget>((record) {
                final status = record.status.toString().toUpperCase();
                final isPresent = status == 'PRESENT';

                return AmsCard(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: isPresent
                          ? Colors.green.withValues(alpha: 0.12)
                          : Colors.red.withValues(alpha: 0.12),
                      child: Icon(
                        isPresent ? Icons.check_circle : Icons.cancel,
                        color: isPresent ? Colors.green : Colors.red,
                      ),
                    ),
                    title: Text(
                      record.subjectName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Date: ${record.sessionDate ?? '-'}\n'
                      'Session: ${record.sessionId}',
                    ),
                    trailing: Text(
                      status,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: isPresent ? Colors.green : Colors.red,
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}
