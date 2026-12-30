
class ApiConfig {
  ApiConfig._();

  // Configure the backend URL using --dart-define.
  // Android Emulator default: http://10.0.2.2:8000
  // Physical Android device: use your PC's LAN IP.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  // API timeouts
  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 45);

  // Authentication
  static const String login = '/auth/login';

  // Student APIs
  static const String studentRegister = '/students/register-with-face';
  static const String students = '/students/';

  // Teacher APIs
  static const String teachers = '/teachers/';

  // Subject APIs
  static const String subjects = '/subjects/';

  // Lecture session APIs
  static const String allLectureSessions = '/lecture_sessions/';
  static const String activeLectures = '/lecture_sessions/active';
  static const String teacherSubjects = '/lecture_sessions/my-subjects';
  static const String teacherClassrooms = '/lecture_sessions/classrooms';
  static const String createLecture = '/lecture_sessions/teacher/create';

  static String startLecture(String id) =>
      '/lecture_sessions/$id/start';

  static String stopLecture(String id) =>
      '/lecture_sessions/$id/stop';

  // Face verification APIs
  static const String faceRegister = '/face_verifications/register';
  static const String faceVerify = '/face_verifications/verify';

  // Wi-Fi verification APIs
  static const String wifiVerify = '/wifi_verifications/verify';
  static const String wifiSettings = '/wifi_settings/';

  // Attendance APIs
  static const String markAttendance = '/attendance/mark';
  static const String myAttendanceHistory = '/attendance/my-history';
  static const String myAttendanceSummary = '/attendance/my-summary';

  static String manualAttendance(String sessionId, int studentId) =>
      '/attendance/manual/$sessionId/$studentId';

  // Classroom APIs
  static const String classrooms = '/classrooms/';
}
