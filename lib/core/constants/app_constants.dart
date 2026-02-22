// lib/core/constants/app_constants.dart

class AppConstants {
  // static const String baseUrl = 'https://api.camplearn.org/api/v1';
  static const String baseUrl = 'https://camplearn-backend.onrender.com/api/v1';
  static const String appName = 'CampLearn';
  static const String tokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userKey = 'user_data';
  static const int pageSize = 20;
}

class ApiEndpoints {
  // Auth
  static const String login = '/auth/login/';
  static const String register = '/auth/register/';
  static const String logout = '/auth/logout/';
  static const String tokenRefresh = '/auth/token/refresh/';

  // Users
  static const String me = '/users/me/';
  static const String myProgress = '/users/me/progress/';

  // Camps
  static const String camps = '/camps/';
  static String campDetail(String id) => '/camps/$id/';
  static String campFacilitators(String id) => '/camps/$id/facilitators/';

  // Courses
  static const String courses = '/courses/';
  static String courseDetail(String id) => '/courses/$id/';
  static String courseLessons(String id) => '/courses/$id/lessons/';

  // Lessons
  static String lessonDetail(String id) => '/lessons/$id/';
  static String lessonDownload(String id) => '/lessons/$id/download/';

  // Quizzes
  static String lessonQuiz(String lessonId) => '/lessons/$lessonId/quiz/list/';
  static String quizSubmit(String quizId) => '/quizzes/$quizId/submit/';
  static String myQuizResults = '/quizzes/results/me/';

  // Gamification
  static const String badges = '/gamification/badges/';
  static const String leaderboard = '/gamification/leaderboard/';
  static const String points = '/gamification/points/';

  // Analytics
  static const String platformAnalytics = '/analytics/platform/';
  static String campAnalytics(String id) => '/analytics/camp/$id/';
  static String courseAnalytics(String id) => '/analytics/course/$id/';

  // Devices
  static const String deviceRegister = '/devices/register/';
  static const String deviceSync = '/devices/sync/';
  static const String deviceUpdates = '/devices/updates/';

  // Admin
  static const String adminUsers = '/admin-api/users/';
  static const String adminFacilitators = '/admin-api/facilitators/';
  static String suspendUser(String id) => '/admin-api/users/$id/suspend/';
}
