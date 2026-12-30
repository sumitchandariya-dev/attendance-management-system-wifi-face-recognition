class ApiMessageModel {
  final String message;

  const ApiMessageModel({required this.message});

  factory ApiMessageModel.fromJson(Map<String, dynamic> json) {
    return ApiMessageModel(
      message: json['message']?.toString() ?? '',
    );
  }
}
