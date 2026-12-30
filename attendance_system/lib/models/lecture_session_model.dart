class LectureSessionModel {
  final String sessionId;
  final int teacherId;
  final int subjectId;
  final int classroomId;
  final String? sessionDate;
  final String? startTime;
  final String? endTime;
  final String? status;
  final int? durationMinutes;
  final String? subjectName, roomName, buildingName, teacherName;

  const LectureSessionModel({
    required this.sessionId,
    required this.teacherId,
    required this.subjectId,
    required this.classroomId,
    this.sessionDate,
    this.startTime,
    this.endTime,
    this.status,
    this.durationMinutes, this.subjectName, this.roomName, this.buildingName, this.teacherName,
  });

  factory LectureSessionModel.fromJson(Map<String, dynamic> json) {
    return LectureSessionModel(
      sessionId: json['session_id']?.toString() ?? '',
      teacherId: _sessionInt(json['teacher_id']),
      subjectId: _sessionInt(json['subject_id']),
      classroomId: _sessionInt(json['classroom_id']),
      sessionDate: json['session_date']?.toString(),
      startTime: json['start_time']?.toString(),
      endTime: json['end_time']?.toString(),
      status: json['status']?.toString(),
      durationMinutes: json['duration_minutes'] == null
          ? null
          : _sessionInt(json['duration_minutes']),
      subjectName: json['subject_name']?.toString(),
      roomName: json['room_name']?.toString(),
      buildingName: json['building_name']?.toString(),
      teacherName: json['teacher_name']?.toString(),
    );
  }
}

int _sessionInt(dynamic value) => int.tryParse(value.toString()) ?? 0;
