class LoginResponse {
  final String message;
  final String accessToken;
  final String tokenType;
  final int userId;
  final int roleId;
  final String roleName;
  final int? adminId;
  final int? teacherId;
  final int? studentId;

  const LoginResponse({
    required this.message,
    required this.accessToken,
    required this.tokenType,
    required this.userId,
    required this.roleId,
    required this.roleName,
    this.adminId,
    this.teacherId,
    this.studentId,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      message: json['message']?.toString() ?? '',
      accessToken: json['access_token']?.toString() ?? '',
      tokenType: json['token_type']?.toString() ?? 'bearer',
      userId: _toInt(json['user_id']),
      roleId: _toInt(json['role_id']),
      roleName: json['role_name']?.toString() ?? '',
      adminId: _nullableInt(json['admin_id']),
      teacherId: _nullableInt(json['teacher_id']),
      studentId: _nullableInt(json['student_id']),
    );
  }

  Map<String, dynamic> toJson() => {
    'message': message,
    'access_token': accessToken,
    'token_type': tokenType,
    'user_id': userId,
    'role_id': roleId,
    'role_name': roleName,
    if (adminId != null) 'admin_id': adminId,
    if (teacherId != null) 'teacher_id': teacherId,
    if (studentId != null) 'student_id': studentId,
  };
}

int _toInt(dynamic value) => int.tryParse(value.toString()) ?? 0;
int? _nullableInt(dynamic value) =>
    value == null ? null : int.tryParse(value.toString());
