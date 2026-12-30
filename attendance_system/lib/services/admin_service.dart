import 'package:dio/dio.dart';

import '../config/api_config.dart';
import 'api_client.dart';
import 'response_parser.dart';

class AdminService {
  final Dio _dio = ApiClient.instance.dio;
  Future<List<Map<String, dynamic>>> getStudents() async =>
      ResponseParser.list((await _dio.get(ApiConfig.students)).data);
  Future<List<Map<String, dynamic>>> getTeachers() async =>
      ResponseParser.list((await _dio.get(ApiConfig.teachers)).data);
  Future<List<Map<String, dynamic>>> getSubjects() async =>
      ResponseParser.list((await _dio.get(ApiConfig.subjects)).data);
  Future<List<Map<String, dynamic>>> getLectureSessions() async =>
      ResponseParser.list((await _dio.get(ApiConfig.allLectureSessions)).data);
  Future<List<Map<String, dynamic>>> getClassrooms() async =>
      ResponseParser.list((await _dio.get(ApiConfig.classrooms)).data);
  Future<Map<String, dynamic>> getWifiSettings() async {
   final response = await _dio.get(ApiConfig.wifiSettings);

   return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> saveWifiSettings({
   required String ssid,
   required String gatewayIp,
   required String subnetMask,
  }) async {
   final response = await _dio.put(
    ApiConfig.wifiSettings,
    data: {
     'authorized_wifi_ssid': ssid,
     'gateway_ip': gatewayIp,
     'subnet_mask': subnetMask,
    },
   );

   return Map<String, dynamic>.from(response.data);
  }
  Future<List<Map<String, dynamic>>> list(String endpoint) async =>
      ResponseParser.list((await _dio.get(endpoint)).data);
  Future<dynamic> create(String endpoint, Map<String, dynamic> data) async =>
      (await _dio.post(endpoint, data: data)).data;
  Future<dynamic> update(
    String endpoint,
    String id,
    Map<String, dynamic> data,
  ) async => (await _dio.put('$endpoint$id', data: data)).data;
  Future<dynamic> delete(String endpoint, String id) async =>
      (await _dio.delete('$endpoint$id')).data;
}
