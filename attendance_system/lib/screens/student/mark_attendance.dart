
import 'dart:io';
import 'package:dio/dio.dart';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/lecture_session_model.dart';
import '../../services/lecture_session_service.dart';
import '../../services/wifi_verification_service.dart';
import '../../services/face_verification_service.dart';
import '../../services/attendance_service.dart';
import '../shared/ams_screen.dart';

class MarkAttendance extends StatefulWidget {
 const MarkAttendance({super.key});

 @override
 State<MarkAttendance> createState() => _MarkAttendanceState();
}

class _MarkAttendanceState extends State<MarkAttendance> {
 late Future<List<LectureSessionModel>> _sessions;
 final TextEditingController _sessionIdController = TextEditingController();

 LectureSessionModel? _selected;
 File? _photo;

 bool _busy = false;
 bool _wifiOk = false;
 bool _faceOk = false;
 bool _attendanceMarked = false;

 Map<String, String>? _wifiDetails;

 String? _message;

 @override
 void initState() {
  super.initState();
  _sessions = LectureSessionService().getActiveLectures();
 }

 @override
 void dispose() {
  _sessionIdController.dispose();
  super.dispose();
 }

 Future<void> _joinSession() async {
  final sessionId = _sessionIdController.text.trim();
  if (sessionId.isEmpty) {
   setState(() => _message = 'Please enter the Session ID.');
   return;
  }
  setState(() { _busy = true; _message = null; _selected = null; });
  try {
   final joined = await LectureSessionService().joinSession(sessionId);
   final raw = joined['session'] is Map
       ? Map<String, dynamic>.from(joined['session'])
       : Map<String, dynamic>.from(joined);
   final details = joined['session_details'] is Map
       ? Map<String, dynamic>.from(joined['session_details'])
       : <String, dynamic>{};
   final session = <String, dynamic>{...raw, ...details};
   if (!mounted) return;
   setState(() {
    _selected = LectureSessionModel.fromJson(session);
    _wifiOk = false; _faceOk = false; _photo = null;
    _wifiDetails = null; _attendanceMarked = false;
    _message = joined['message']?.toString() ?? 'Successfully joined attendance session.';
   });
  } catch (e) {
   if (!mounted) return;
   String message = e.toString();
   if (e is DioException) {
    final data = e.response?.data;
    if (data is Map && data['detail'] != null) message = data['detail'].toString();
   }
   setState(() { _selected = null; _message = 'Unable to join session: $message'; });
  } finally { if (mounted) setState(() => _busy = false); }
 }

 void _choose(LectureSessionModel? value) {
  setState(() {
   _selected = value;
   _wifiOk = false;
   _faceOk = false;
   _photo = null;
   _wifiDetails = null;
   _message = null;
   _attendanceMarked = false;
  });
 }

 Future<void> _capture() async {
  final image = await ImagePicker().pickImage(
   source: ImageSource.camera,
   imageQuality: 85,
  );

  if (image != null && mounted) {
   setState(() {
    _photo = File(image.path);
    _faceOk = false;
    _message = null;
   });
  }
 }

 // Automatically retrieve Android Wi-Fi details and verify them.
 Future<void> _wifi() async {
  if (_selected == null) {
   setState(() {
    _message = 'Please select an active lecture first.';
   });
   return;
  }

  setState(() {
   _busy = true;
   _message = null;
   _wifiOk = false;
   _faceOk = false;
   _wifiDetails = null;
  });

  try {
   final response =
   await WifiVerificationService().verifyCurrentWifi(
    sessionId: _selected!.sessionId,
   );

   // Accept Boolean true or String "true".
   debugPrint('========== WIFI VERIFICATION DEBUG ==========');
   debugPrint('Complete response: $response');
   debugPrint('Verified value: ${response['verified']}');
   debugPrint('Verified type: ${response['verified'].runtimeType}');
   debugPrint('Message: ${response['message']}');

   final rawVerified = response['verified'];

   final verified = rawVerified == true ||
       rawVerified?.toString().toLowerCase() == 'true';

   debugPrint('Final Wi-Fi status: $verified');
   debugPrint('=============================================');

   final details = response['network_details'];

   if (!mounted) return;

   setState(() {
    _wifiOk = verified;

    if (details is Map) {
     _wifiDetails = Map<String, String>.from(
      details.map(
           (key, value) => MapEntry(
        key.toString(),
        value.toString(),
       ),
      ),
     );
    }

    _message = response['message']?.toString() ??
        (verified
            ? 'Wi-Fi verification successful.'
            : 'Wi-Fi verification failed.');
   });
  } catch (e) {
   if (!mounted) return;

   setState(() {
    _wifiOk = false;
    _faceOk = false;
    _wifiDetails = null;
    _message = 'Wi-Fi verification failed: $e';
   });
  } finally {
   if (mounted) {
    setState(() => _busy = false);
   }
  }
 }

 Future<void> _face() async {
  if (_selected == null || _photo == null || !_wifiOk) {
   setState(() {
    _message = 'Verify Wi-Fi first and capture your face.';
   });
   return;
  }

  setState(() {
   _busy = true;
   _message = null;
  });

  try {
   final response = await FaceVerificationService().verifyFace(
    sessionId: _selected!.sessionId,
    image: _photo!,
   );

   final rawVerified =
   response is Map ? response['verified'] : null;

   final verified = rawVerified == true ||
       rawVerified?.toString().toLowerCase() == 'true';

   if (!mounted) return;

   setState(() {
    _faceOk = verified;
    _message = response is Map
        ? response['message']?.toString()
        : 'Face verification completed.';
   });
  } catch (e) {
   if (!mounted) return;

   setState(() {
    _faceOk = false;
    _message = 'Face verification failed: $e';
   });
  } finally {
   if (mounted) {
    setState(() => _busy = false);
   }
  }
 }

 Future<void> _mark() async {
  if (_selected == null || !_wifiOk || !_faceOk) {
   setState(() {
    _message = 'Both Wi-Fi and face verification must succeed.';
   });
   return;
  }

  if (_attendanceMarked || _busy) return;

  setState(() {
   _busy = true;
   _message = null;
  });

  try {
   final response = await AttendanceService().markAttendance(
    _selected!.sessionId,
   );

   if (!mounted) return;

   final message = response is Map
       ? response['message']?.toString() ??
       'Attendance marked successfully!'
       : 'Attendance marked successfully!';

   setState(() {
    _attendanceMarked = true;
    _message = message;
   });

   ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
     const SnackBar(
      content: Text(
       'Attendance marked successfully!',
       style: TextStyle(fontWeight: FontWeight.w600),
      ),
      backgroundColor: Colors.green,
      duration: Duration(seconds: 2),
     ),
    );

   await Future.delayed(const Duration(seconds: 2));

   if (!mounted) return;

   Navigator.of(context).pop();
  } catch (e) {
   if (!mounted) return;

   setState(() {
    _message = 'Attendance could not be marked: $e';
   });

   ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
     content: Text('Attendance failed: $e'),
     backgroundColor: Colors.red,
    ),
   );
  } finally {
   if (mounted) {
    setState(() => _busy = false);
   }
  }
 }

 Widget _detail(String key, String value) {
  return Padding(
   padding: const EdgeInsets.symmetric(vertical: 3),
   child: Row(
    children: [
     SizedBox(
      width: 90,
      child: Text(
       key,
       style: const TextStyle(color: amsMuted),
      ),
     ),
     Expanded(
      child: Text(
       value,
       style: const TextStyle(
        fontWeight: FontWeight.w700,
        color: amsNavy,
       ),
      ),
     ),
    ],
   ),
  );
 }

 @override
 Widget build(BuildContext context) {
  return AmsScreen(
   title: 'Mark Attendance',
   child: FutureBuilder<List<LectureSessionModel>>(
    future: _sessions,
    builder: (context, snapshot) {
     return ListView(
      padding: const EdgeInsets.all(16),
      children: [
       const Text(
        'Join your active lecture',
        style: TextStyle(
         fontSize: 19,
         fontWeight: FontWeight.w800,
         color: amsNavy,
        ),
       ),
       const SizedBox(height: 6),
       const Text(
        'Attendance is recorded against the selected lecture session.',
        style: TextStyle(color: amsMuted),
       ),
       const SizedBox(height: 18),

       if (snapshot.connectionState ==
           ConnectionState.waiting)
        const Center(
         child: CircularProgressIndicator(),
        ),

       if (snapshot.hasError)
        Text(
         'Could not load active lectures: ${snapshot.error}',
        ),

       if (snapshot.hasData && snapshot.data!.isEmpty)
        const AmsEmptyState(
         title: 'No active lecture',
         message:
         'Ask your teacher to start the attendance session.',
        ),

       TextField(
        controller: _sessionIdController,
        textCapitalization: TextCapitalization.characters,
        decoration: const InputDecoration(
         labelText: 'Enter Session ID',
         hintText: 'Example: S2612180001',
         prefixIcon: Icon(Icons.confirmation_number_outlined),
         border: OutlineInputBorder(),
        ),
        enabled: !_busy && !_attendanceMarked,
       ),
       const SizedBox(height: 10),
       SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
         onPressed: _busy || _attendanceMarked ? null : _joinSession,
         icon: const Icon(Icons.login),
         label: const Text('Join Attendance'),
        ),
       ),
       if (snapshot.hasData && snapshot.data!.isNotEmpty) ...[
        const SizedBox(height: 8),
        Text(
         'You can also join by entering the Session ID shown by your teacher.',
         style: TextStyle(color: amsMuted, fontSize: 12),
        ),
       ],

       if (_selected != null) ...[
        const SizedBox(height: 12),

        Container(
         padding: const EdgeInsets.all(14),
         decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
         ),
         child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
           _detail('Session ID', _selected!.sessionId),
           _detail(
            'Subject',
            _selected!.subjectName ??
                '${_selected!.subjectId}',
           ),
           _detail(
            'Teacher',
            _selected!.teacherName ?? '—',
           ),
           _detail(
            'Classroom',
            '${_selected!.roomName ?? _selected!.classroomId} '
                '${_selected!.buildingName ?? ''}',
           ),
           _detail(
            'Duration',
            '${_selected!.durationMinutes ?? 10} minutes',
           ),
          ],
         ),
        ),

        const SizedBox(height: 18),

        // Automatically retrieved Wi-Fi details.
        Container(
         padding: const EdgeInsets.all(14),
         decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
           color: _wifiOk
               ? Colors.green
               : Colors.grey.shade300,
          ),
         ),
         child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
           Row(
            children: [
             Icon(
              _wifiOk
                  ? Icons.wifi
                  : Icons.wifi_find,
              color: _wifiOk ? Colors.green : amsBlue,
             ),
             const SizedBox(width: 8),
             const Expanded(
              child: Text(
               'Automatic Wi-Fi Detection',
               style: TextStyle(
                fontWeight: FontWeight.w700,
                color: amsNavy,
               ),
              ),
             ),
             if (_wifiOk)
              const Icon(
               Icons.check_circle,
               color: Colors.green,
              ),
            ],
           ),

           const SizedBox(height: 10),

           if (_wifiDetails == null)
            const Text(
             'Your connected Wi-Fi details will appear here after verification.',
             style: TextStyle(color: amsMuted),
            )
           else ...[
            _detail(
             'SSID',
             _wifiDetails!['student_wifi_ssid'] ?? '—',
            ),
            _detail(
             'Device IP',
             _wifiDetails!['device_ip'] ?? '—',
            ),
            _detail(
             'Gateway',
             _wifiDetails!['gateway_ip'] ?? '—',
            ),
            _detail(
             'Subnet',
             _wifiDetails!['subnet_mask'] ?? '—',
            ),
           ],
          ],
         ),
        ),

        const SizedBox(height: 10),

        OutlinedButton.icon(
         onPressed:
         _busy || _attendanceMarked ? null : _wifi,
         icon: Icon(
          _wifiOk ? Icons.check_circle : Icons.wifi,
         ),
         label: Text(
          _wifiOk
              ? 'Wi-Fi Verified'
              : 'Verify Campus Wi-Fi',
         ),
        ),

        const Divider(height: 28),

        if (_photo != null)
         ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.file(
           _photo!,
           height: 180,
           fit: BoxFit.cover,
          ),
         ),

        OutlinedButton.icon(
         onPressed:
         _busy || _attendanceMarked ? null : _capture,
         icon: const Icon(Icons.camera_alt),
         label: const Text('Capture Face'),
        ),

        OutlinedButton.icon(
         onPressed: _busy ||
             _attendanceMarked ||
             _photo == null ||
             !_wifiOk
             ? null
             : _face,
         icon: Icon(
          _faceOk ? Icons.check_circle : Icons.face,
         ),
         label: Text(
          _faceOk ? 'Face Verified' : 'Verify Face',
         ),
        ),

        const SizedBox(height: 14),

        SizedBox(
         width: double.infinity,
         child: FilledButton.icon(
          onPressed: _busy ||
              _attendanceMarked ||
              !_wifiOk ||
              !_faceOk
              ? null
              : _mark,
          icon: const Icon(Icons.fact_check),
          label: const Text('Mark Attendance'),
         ),
        ),
       ],

       if (_busy)
        const Padding(
         padding: EdgeInsets.all(12),
         child: Center(
          child: CircularProgressIndicator(),
         ),
        ),

       if (_message != null)
        Padding(
         padding: const EdgeInsets.only(top: 12),
         child: Text(
          _message!,
          style: TextStyle(
           color: _attendanceMarked ||
               (_wifiOk && _faceOk)
               ? Colors.green
               : Colors.red,
           fontWeight: FontWeight.w600,
          ),
         ),
        ),
      ],
     );
    },
   ),
  );
 }
}
