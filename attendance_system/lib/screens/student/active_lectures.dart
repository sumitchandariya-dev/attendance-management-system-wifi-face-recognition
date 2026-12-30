
import 'package:flutter/material.dart';

import '../../services/lecture_session_service.dart';
import '../shared/ams_screen.dart';

class ActiveLectures extends StatefulWidget {
  const ActiveLectures({super.key});

  @override
  State<ActiveLectures> createState() => _ActiveLecturesState();
}

class _ActiveLecturesState extends State<ActiveLectures> {
  late Future<dynamic> _future;

  @override
  void initState() {
    super.initState();
    _loadLectures();
  }

  void _loadLectures() {
    _future = LectureSessionService().getActiveLectures();
  }

  void _refresh() {
    setState(_loadLectures);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF183153),
        elevation: 0,
        title: const Text(
          'Active Lectures',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            AmsCard(
              child: Row(
                children: [
                  const Icon(
                    Icons.cast_for_education_outlined,
                    size: 42,
                    color: Color(0xFF1479E8),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Text(
                      'Select the active lecture assigned to your course and semester. Attendance is linked to this session.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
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
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(28),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return AmsCard(
                    child: Column(
                      children: [
                        Text(
                          'Unable to load active lectures: ${snapshot.error}',
                        ),
                        TextButton(
                          onPressed: _refresh,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                final rows = snapshot.data ?? [];

                if (rows.isEmpty) {
                  return const AmsEmptyState(
                    title: 'No active lectures',
                    message:
                    'There are no active sessions for your course right now.',
                  );
                }

                return Column(
                  children: rows.map<Widget>((lecture) {
                    final classroom =
                        lecture.roomName ?? 'Classroom unavailable';
                    final building = lecture.buildingName;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: AmsCard(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.menu_book,
                                  color: Color(0xFF1479E8),
                                ),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Text(
                                    lecture.subjectName ??
                                        'Subject ${lecture.subjectId}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding:
                                  const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withValues(
                                      alpha: 0.10,
                                    ),
                                    borderRadius:
                                    BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    'ACTIVE',
                                    style: TextStyle(
                                      color: Colors.green,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text('Classroom: $classroom'
                                '${building == null ? '' : ' • $building'}'),
                            if (lecture.teacherName != null &&
                                lecture.teacherName
                                    .toString()
                                    .isNotEmpty)
                              Text(
                                'Teacher: ${lecture.teacherName}',
                              ),
                            if (lecture.durationMinutes != null)
                              Text(
                                'Duration: ${lecture.durationMinutes} minutes',
                              ),
                            const SizedBox(height: 12),
                            const Text(
                              'Open Mark Attendance to verify Wi-Fi and face for this session.',
                              style: TextStyle(
                                color: Color(0xFF7A8798),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
