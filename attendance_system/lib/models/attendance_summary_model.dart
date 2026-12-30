class AttendanceSubjectSummary {
  final int subjectId;
  final String subjectName;
  final int totalLectures;
  final int present;
  final int absent;
  final double percentage;

  const AttendanceSubjectSummary({
    required this.subjectId,
    required this.subjectName,
    required this.totalLectures,
    required this.present,
    required this.absent,
    required this.percentage,
  });

  factory AttendanceSubjectSummary.fromJson(Map<String, dynamic> json) {
    return AttendanceSubjectSummary(
      subjectId: _summaryInt(json['subject_id']),
      subjectName: json['subject_name']?.toString() ?? '',
      totalLectures: _summaryInt(json['total_lectures']),
      present: _summaryInt(json['present']),
      absent: _summaryInt(json['absent']),
      percentage: _summaryDouble(json['percentage']),
    );
  }
}

class AttendanceSummaryModel {
  final List<AttendanceSubjectSummary> subjects;
  final int totalLectures;
  final int present;
  final int absent;
  final double percentage;

  const AttendanceSummaryModel({
    required this.subjects,
    required this.totalLectures,
    required this.present,
    required this.absent,
    required this.percentage,
  });

  factory AttendanceSummaryModel.fromJson(Map<String, dynamic> json) {
    final rawSubjects = json['subjects'] as List? ?? [];
    return AttendanceSummaryModel(
      subjects: rawSubjects
          .whereType<Map>()
          .map((item) => AttendanceSubjectSummary.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList(),
      totalLectures: _summaryInt(json['total_lectures']),
      present: _summaryInt(json['present']),
      absent: _summaryInt(json['absent']),
      percentage: _summaryDouble(json['percentage']),
    );
  }
}

int _summaryInt(dynamic value) => int.tryParse(value.toString()) ?? 0;
double _summaryDouble(dynamic value) =>
    double.tryParse(value.toString()) ?? 0.0;
