import 'dart:io';
import 'package:dio/dio.dart';
import '../config/api_config.dart';
import 'api_client.dart';

class FaceVerificationService {
  final Dio _dio = ApiClient.instance.dio;

  Future<dynamic> registerFace(File image) async {
    final form = FormData.fromMap({
      'image': await MultipartFile.fromFile(
        image.path,
        filename: image.uri.pathSegments.last,
      ),
    });
    final response = await _dio.post(ApiConfig.faceRegister, data: form);
    return response.data;
  }

  Future<dynamic> verifyFace({
    required String sessionId,
    required File image,
  }) async {
    final form = FormData.fromMap({
      'image': await MultipartFile.fromFile(
        image.path,
        filename: image.uri.pathSegments.last,
      ),
    });
    final response = await _dio.post(
      ApiConfig.faceVerify,
      queryParameters: {'session_id': sessionId},
      data: form,
    );
    return response.data;
  }
}
