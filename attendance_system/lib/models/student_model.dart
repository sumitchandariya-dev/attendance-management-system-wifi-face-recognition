class StudentModel {
  final int studentId;
  final int userId;
  final String enrollmentNo;
  final String firstName;
  final String lastName;
  final int departmentId;
  final int courseId;
  final int semester;
  final String? division;
  final bool faceRegistered;

  const StudentModel({
    required this.studentId,
    required this.userId,
    required this.enrollmentNo,
    required this.firstName,
    required this.lastName,
    required this.departmentId,
    required this.courseId,
    required this.semester,
    this.division,
    required this.faceRegistered,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      studentId: _intValue(json['student_id']),
      userId: _intValue(json['user_id']),
      enrollmentNo: json['enrollment_no']?.toString() ?? '',
      firstName: json['fname']?.toString() ?? '',
      lastName: json['lname']?.toString() ?? '',
      departmentId: _intValue(json['department_id']),
      courseId: _intValue(json['course_id']),
      semester: _intValue(json['semester']),
      division: json['division']?.toString(),
      faceRegistered: json['face_registered'] == true ||
          json['face_registered'] == 1,
    );
  }
}

int _intValue(dynamic value) => int.tryParse(value.toString()) ?? 0;
