import 'dart:async';
import 'package:flutter/material.dart';
import '../../services/lecture_session_service.dart';
import '../shared/ams_screen.dart';

class ActiveSessions extends StatefulWidget {
 const ActiveSessions({super.key});

 @override
 State<ActiveSessions> createState() => _ActiveSessionsState();
}

class _ActiveSessionsState extends State<ActiveSessions> {
 final _api = LectureSessionService();
 late Future<List<Map<String, dynamic>>> _future;

 @override
 void initState() {
  super.initState();
  _reload();
 }

 void _reload() {
  _future = _api.getTeacherActiveSessions();
 }

 String _minutesLeft(Map<String, dynamic> r) {
  final seconds = int.tryParse('${r['remaining_seconds'] ?? 0}');
  if (seconds != null) return '${(seconds / 60).ceil()}';
  return '${r['remaining_minutes'] ?? 0}';
 }

 @override
 Widget build(BuildContext context) {
  return AmsScreen(
   title: 'Active Sessions',
   child: FutureBuilder<List<Map<String, dynamic>>>(
    future: _future,
    builder: (c, s) {
     if (s.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
     }
     if (s.hasError) {
      return Center(
          child: Text('Could not load active sessions: ${s.error}'));
     }
     final rows = s.data ?? [];
     if (rows.isEmpty) {
      return const Center(child: Text('No active sessions found.'));
     }
     return RefreshIndicator(
      onRefresh: () async {
       setState(_reload);
       await _future;
      },
      child: ListView(
       padding: const EdgeInsets.all(16),
       children: rows.map((r) {
        return Card(
         color: Colors.white,
         child: ListTile(
          leading: const Icon(Icons.timer, color: Colors.green),
          title: Text(
           '${r['subject_name'] ?? 'Subject'} · ${r['room_name'] ?? 'Room'}',
           style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
           'Session: ${r['session_id']}\n${_minutesLeft(r)} minutes remaining',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
           context,
           MaterialPageRoute(
            builder: (_) => ActiveSessionDetail(session: r),
           ),
          ).then((_) {
           if (mounted) setState(_reload);
          }),
         ),
        );
       }).toList(),
      ),
     );
    },
   ),
  );
 }
}

class ActiveSessionDetail extends StatefulWidget {
 final Map<String, dynamic> session;
 const ActiveSessionDetail({super.key, required this.session});

 @override
 State<ActiveSessionDetail> createState() => _ActiveSessionDetailState();
}

class _ActiveSessionDetailState extends State<ActiveSessionDetail> {
 Timer? _timer;
 late int _seconds;
 bool _busy = false;
 bool _stopped = false;

 @override
 void initState() {
  super.initState();

  // CreateSession opens this page directly and may not include remaining_seconds.
  // In that case calculate it from the backend's end_time instead of treating
  // the session as already expired.
  final suppliedSeconds = int.tryParse(
    '${widget.session['remaining_seconds'] ?? ''}',
  );
  final endTimeText = widget.session['end_time']?.toString();
  final parsedEndTime = endTimeText == null
      ? null
      : DateTime.tryParse(endTimeText)?.toLocal();
  final calculatedSeconds = parsedEndTime == null
      ? null
      : parsedEndTime.difference(DateTime.now()).inSeconds;

  _seconds = suppliedSeconds != null && suppliedSeconds > 0
      ? suppliedSeconds
      : (calculatedSeconds != null
          ? calculatedSeconds.clamp(0, 600)
          : (int.tryParse('${widget.session['duration_minutes'] ?? 10}') ?? 10) * 60);

  _timer = Timer.periodic(const Duration(seconds: 1), (_) {
   if (!mounted || _stopped) return;
   if (_seconds > 0) {
    setState(() => _seconds--);
   } else {
    _stop(auto: true);
   }
  });
 }

 @override
 void dispose() {
  _timer?.cancel();
  super.dispose();
 }

 String get _clock =>
     '${(_seconds ~/ 60).toString().padLeft(2, '0')}:${(_seconds % 60).toString().padLeft(2, '0')}';

 Future<void> _stop({bool auto = false}) async {
  if (_busy || _stopped) return;
  setState(() => _busy = true);
  try {
   await LectureSessionService().stopLecture('${widget.session['session_id']}');
   _stopped = true;
   _timer?.cancel();
   if (!mounted) return;
   ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(auto
        ? 'Attendance time completed. Session closed.'
        : 'Attendance stopped successfully.'),
   ));
   Navigator.of(context).popUntil((route) => route.isFirst);
  } catch (e) {
   if (mounted) {
    _timer?.cancel();
    ScaffoldMessenger.of(context).showSnackBar(
     SnackBar(content: Text('Could not stop session: $e')),
    );
    setState(() => _busy = false);
   }
  }
 }

 @override
 Widget build(BuildContext context) {
  final s = widget.session;
  return AmsScreen(
   title: 'Active Session',
   child: ListView(
    padding: const EdgeInsets.all(16),
    children: [
     Card(
      color: Colors.white,
      child: Padding(
       padding: const EdgeInsets.all(20),
       child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
         Row(
          children: [
           Expanded(
            child: Text(
             '${s['subject_name'] ?? 'Subject'} · ${s['room_name'] ?? 'Room'}',
             style: const TextStyle(
                 fontSize: 19, fontWeight: FontWeight.w800),
            ),
           ),
           const Chip(label: Text('Active')),
          ],
         ),
         const SizedBox(height: 12),
         Text('Session: ${s['session_id']}'),
         const SizedBox(height: 22),
         Center(
          child: Text(
           _clock,
           style: const TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.w900,
            color: Colors.blue,
           ),
          ),
         ),
         const Center(
          child: Text(
           'TIME REMAINING',
           style: TextStyle(
               letterSpacing: 1, fontWeight: FontWeight.w700),
          ),
         ),
         const SizedBox(height: 16),
         Text('Classroom: ${s['room_name'] ?? '—'}'),
         Text('Duration: ${s['duration_minutes'] ?? 10} minutes'),
        ],
       ),
      ),
     ),
     const SizedBox(height: 18),
     FilledButton.icon(
      style: FilledButton.styleFrom(backgroundColor: Colors.red),
      onPressed: _busy ? null : () => _stop(),
      icon: const Icon(Icons.stop),
      label: Text(_busy ? 'Please wait...' : 'Stop Attendance'),
     ),
     const SizedBox(height: 8),
     const Text(
      'When the 10-minute timer reaches zero, attendance will be stopped automatically and you will return to the Teacher Dashboard.',
      style: TextStyle(color: Colors.grey),
     ),
    ],
   ),
  );
 }
}