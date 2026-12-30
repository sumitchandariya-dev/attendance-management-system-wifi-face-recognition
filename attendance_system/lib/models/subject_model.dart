class SubjectModel {
  final int subjectId;
  final String subjectName;
  final int courseId;
  final int semester;
  const SubjectModel({required this.subjectId, required this.subjectName, required this.courseId, required this.semester});
  factory SubjectModel.fromJson(Map<String,dynamic> json) => SubjectModel(
    subjectId: int.tryParse('${json['subject_id'] ?? json['id'] ?? ''}') ?? 0,
    subjectName: '${json['subject_name'] ?? json['name'] ?? 'Subject'}',
    courseId: int.tryParse('${json['course_id'] ?? 0}') ?? 0,
    semester: int.tryParse('${json['semester'] ?? 0}') ?? 0,
  );
}
