import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../models/lecture_session_model.dart';
import '../models/subject_model.dart';
import 'api_client.dart';
import 'response_parser.dart';

class LectureSessionService {
  final Dio _dio = ApiClient.instance.dio;

  Future<Map<String, dynamic>> joinSession(String sessionId) async {
    final response = await _dio.post(
      '/lecture_sessions/join',
      data: {'session_id': sessionId.trim()},
    );
    return Map<String, dynamic>.from(response.data);
  }

  Future<List<LectureSessionModel>> getActiveLectures() async {
    final response = await _dio.get(ApiConfig.activeLectures);
    return ResponseParser.list(response.data).map(LectureSessionModel.fromJson).toList();
  }

  Future<List<Map<String,dynamic>>> getSessionStudents(String sessionId) async {
    final response = await _dio.get('/lecture_sessions/$sessionId/students');
    return ResponseParser.list(response.data);
  }

  Future<List<Map<String,dynamic>>> getTeacherClassrooms() async {
    final response = await _dio.get(ApiConfig.teacherClassrooms);
    return ResponseParser.list(response.data);
  }

  Future<List<SubjectModel>> getTeacherSubjects() async {
    final response = await _dio.get(ApiConfig.teacherSubjects);
    return ResponseParser.list(response.data).map(SubjectModel.fromJson).toList();
  }

  Future<List<Map<String, dynamic>>> getTeacherActiveSessions() async {
    final response = await _dio.get('/lecture_sessions/teacher/active');
    return ResponseParser.list(response.data);
  }

  Future<dynamic> createManualLecture({
    required int subjectId,
    required int classroomId,
  }) async {
    final response = await _dio.post(
      '/lecture_sessions/teacher/manual-create',
      data: {'subject_id': subjectId, 'classroom_id': classroomId},
    );
    return response.data;
  }

  Future<dynamic> createLecture({
    required int subjectId,
    required int classroomId,
  }) async {
    final response = await _dio.post(
      ApiConfig.createLecture,
      data: {'subject_id': subjectId, 'classroom_id': classroomId},
    );
    return response.data;
  }

  Future<dynamic> startLecture(String sessionId) async {
    final response = await _dio.post(
      ApiConfig.startLecture(sessionId),
    );
    return response.data;
  }

  Future<dynamic> stopLecture(String sessionId) async {
    final response = await _dio.post(
      ApiConfig.stopLecture(sessionId),
    );
    return response.data;
  }

}
