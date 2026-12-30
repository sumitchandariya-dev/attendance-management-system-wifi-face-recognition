
import 'package:dio/dio.dart';

import '../config/api_config.dart';
import '../models/login_response.dart';
import 'api_client.dart';
import 'token_storage_service.dart';

class AuthService {
  final Dio _dio = ApiClient.instance.dio;

  Future<LoginResponse> login({
    required String username,
    required String password,
  }) async {
    final response = await _dio.post(
      ApiConfig.login,
      data: {
        'username': username,
        'password': password,
      },
    );

    final result = LoginResponse.fromJson(
      Map<String, dynamic>.from(response.data),
    );

    await TokenStorageService.saveToken(result.accessToken);
    await TokenStorageService.saveRole(result.roleName);

    return result;
  }

  Future<LoginResponse?> restoreSession() async {
    final token = await TokenStorageService.getToken();
    final role = await TokenStorageService.getRole();

    if (token == null ||
        token.trim().isEmpty ||
        role == null ||
        role.trim().isEmpty) {
      return null;
    }

    final normalizedRole = role.trim().toLowerCase();

    final int roleId;

    switch (normalizedRole) {
      case 'admin':
        roleId = 1;
        break;
      case 'teacher':
        roleId = 2;
        break;
      case 'student':
        roleId = 3;
        break;
      default:
        await logout();
        return null;
    }

    return LoginResponse(
      message: 'Session restored',
      accessToken: token,
      tokenType: 'bearer',
      userId: 0,
      roleId: roleId,
      roleName: normalizedRole,
    );
  }

  Future<void> logout() async {
    await TokenStorageService.clear();
  }
}
