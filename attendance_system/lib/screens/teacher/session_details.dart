import 'package:flutter/material.dart';

import '../../services/lecture_session_service.dart';
import '../shared/role_home.dart';

class SessionDetails extends StatefulWidget {
 const SessionDetails({super.key});
 @override
 State<SessionDetails> createState() => _SessionDetailsState();
}

class _SessionDetailsState extends State<SessionDetails> {
 final _id = TextEditingController();
 bool _busy = false;
 String? _status;
 @override
 void dispose() {
  _id.dispose();
  super.dispose();
 }

 Future<void> _run(bool start) async {
  final id = _id.text.trim();
  if (id.isEmpty) {
   ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Enter the lecture session ID')),
   );
   return;
  }
  setState(() => _busy = true);
  try {
   final api = LectureSessionService();
   final r = start ? await api.startLecture(id) : await api.stopLecture(id);
   if (mounted) {
    setState(
         () => _status = start
         ? 'Attendance session started'
         : 'Attendance session stopped',
    );
    ScaffoldMessenger.of(context).showSnackBar(
     SnackBar(content: Text(r['message']?.toString() ?? _status!)),
    );
   }
  } catch (e) {
   if (mounted)
    ScaffoldMessenger.of(
     context,
    ).showSnackBar(SnackBar(content: Text('Could not update session: $e')));
  } finally {
   if (mounted) setState(() => _busy = false);
  }
 }

 @override
 Widget build(BuildContext context) => FeaturePage(
  title: 'Manage Lecture Session',
  description: 'Use the session ID generated when you created the lecture. You can start or stop attendance for your own session.',
  icon: Icons.event_available_outlined,
  children: [
   TextField(
    controller: _id,
    decoration: const InputDecoration(
     labelText: 'Session ID',
     hintText: 'Enter session ID',
     prefixIcon: Icon(Icons.tag),
     border: OutlineInputBorder(),
    ),
   ),
   const SizedBox(height: 14),
   FilledButton.icon(
    onPressed: _busy ? null : () => _run(true),
    icon: const Icon(Icons.play_arrow),
    label: const Text('Start attendance'),
   ),
   const SizedBox(height: 9),
   OutlinedButton.icon(
    onPressed: _busy ? null : () => _run(false),
    icon: const Icon(Icons.stop),
    label: const Text('Stop attendance'),
   ),
   if (_busy)
    const Padding(
     padding: EdgeInsets.all(12),
     child: Center(child: CircularProgressIndicator()),
    ),
   if (_status != null)
    Padding(
     padding: const EdgeInsets.only(top: 12),
     child: Text(
      _status!,
      style: const TextStyle(
       color: Colors.green,
       fontWeight: FontWeight.w700,
      ),
     ),
    ),
  ],
 );
}