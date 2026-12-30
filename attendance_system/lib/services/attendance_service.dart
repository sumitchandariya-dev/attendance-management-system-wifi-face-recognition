import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../models/attendance_history_model.dart';
import '../models/attendance_summary_model.dart';
import 'api_client.dart';
import 'response_parser.dart';

class AttendanceService {
  final Dio _dio = ApiClient.instance.dio;
  Future<dynamic> markAttendance(String sessionId) async =>
      (await _dio.post(ApiConfig.markAttendance, queryParameters: {'session_id': sessionId})).data;
  Future<List<AttendanceHistoryModel>> getMyHistory() async =>
      ResponseParser.list((await _dio.get(ApiConfig.myAttendanceHistory)).data)
          .map(AttendanceHistoryModel.fromJson).toList();
  Future<AttendanceSummaryModel> getMySummary() async {
    final data = (await _dio.get(ApiConfig.myAttendanceSummary)).data;
    return AttendanceSummaryModel.fromJson(Map<String, dynamic>.from(data));
  }
  Future<dynamic> getManualAttendance(String sessionId) async =>
      (await _dio.get('/attendance/manual/$sessionId')).data;

  Future<dynamic> saveManualAttendance({required String sessionId, required List<Map<String, dynamic>> students}) async =>
      (await _dio.post('/attendance/manual/$sessionId/save', data: {'students': students})).data;

  Future<dynamic> updateManualAttendanceBatch({required String sessionId, required List<Map<String, dynamic>> students}) async =>
      (await _dio.put('/attendance/manual/$sessionId/update', data: {'students': students})).data;

  Future<List<Map<String, dynamic>>> getTeacherHistory() async =>
      ResponseParser.list((await _dio.get('/attendance/teacher/history')).data);
}
