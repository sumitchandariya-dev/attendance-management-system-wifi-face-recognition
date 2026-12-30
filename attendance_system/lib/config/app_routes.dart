
class AppRoutes {
  // Common
  static const String splash = '/';
  static const String login = '/login';

  // Admin
  static const String adminDashboard = '/admin/dashboard';
  static const String manageStudents = '/admin/students';
  static const String manageTeachers = '/admin/teachers';
  static const String manageSubjects = '/admin/subjects';
  static const String manageWifi = '/admin/wifi';

  // Teacher
  static const String teacherDashboard = '/teacher/dashboard';
  static const String teacherSubjects = '/teacher/subjects';
  static const String createLecture = '/teacher/create-lecture';
  static const String lectureDetails = '/teacher/lecture-details';
  static const String manualAttendance = '/teacher/manual-attendance';
  static const String activeSessions = '/teacher/active-sessions';
  static const String updateAttendance = '/teacher/update-attendance';
  static const String teacherHistory = '/teacher/attendance-history';

  // Student
  static const String studentDashboard = '/student/dashboard';
  static const String studentRegister = '/student/register';
  static const String activeLectures = '/student/active-lectures';
  static const String markAttendance = '/student/mark-attendance';
  static const String attendanceHistory = '/student/history';
  static const String attendanceSummary = '/student/summary';
}
