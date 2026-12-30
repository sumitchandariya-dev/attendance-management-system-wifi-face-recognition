import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../models/student_model.dart';
import 'api_client.dart';
import 'response_parser.dart';

class StudentService {
  final Dio _dio = ApiClient.instance.dio;

  Future<void> registerWithFace({
    required Map<String, dynamic> studentData,
    required File image,
  }) async {
    final form = FormData.fromMap({
      'student_data': jsonEncode(studentData),
      'image': await MultipartFile.fromFile(
        image.path,
        filename: image.uri.pathSegments.last,
      ),
    });
    await _dio.post(ApiConfig.studentRegister, data: form);
  }

  Future<Map<String,dynamic>> getRegistrationOptions() async {
    final response = await _dio.get('/students/registration-options');
    return Map<String,dynamic>.from(response.data);
  }

  Future<List<StudentModel>> getStudents() async {
    final response = await _dio.get(ApiConfig.students);
return ResponseParser.list(response.data).map(StudentModel.fromJson).toList();
  }
}
