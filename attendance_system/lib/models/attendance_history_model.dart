class AttendanceHistoryModel {
  final int attendanceId;
  final String sessionId;
  final int subjectId;
  final String subjectName;
  final String? sessionDate;
  final String? markedAt;
  final String status;
  final String? remarks;

  const AttendanceHistoryModel({
    required this.attendanceId,
    required this.sessionId,
    required this.subjectId,
    required this.subjectName,
    this.sessionDate,
    this.markedAt,
    required this.status,
    this.remarks,
  });

  factory AttendanceHistoryModel.fromJson(Map<String, dynamic> json) {
    return AttendanceHistoryModel(
      attendanceId: _historyInt(json['attendance_id']),
      sessionId: json['session_id']?.toString() ?? '',
      subjectId: _historyInt(json['subject_id']),
      subjectName: json['subject_name']?.toString() ?? '',
      sessionDate: json['session_date']?.toString(),
      markedAt: json['marked_at']?.toString(),
      status: json['status']?.toString() ?? '',
      remarks: json['remarks']?.toString(),
    );
  }
}

int _historyInt(dynamic value) => int.tryParse(value.toString()) ?? 0;
