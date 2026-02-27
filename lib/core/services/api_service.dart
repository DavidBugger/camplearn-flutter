// lib/core/services/api_service.dart
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';
import '../models/models.dart';

class ApiService {
  late final Dio _dio;
  final FlutterSecureStorage _storage;

  ApiService(this._storage) {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Content-Type': 'application/json'},
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: AppConstants.tokenKey);
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          final refreshed = await _refreshToken();
          if (refreshed) {
            final token = await _storage.read(key: AppConstants.tokenKey);
            error.requestOptions.headers['Authorization'] = 'Bearer $token';
            final retryResponse = await _dio.fetch(error.requestOptions);
            handler.resolve(retryResponse);
            return;
          }
        }
        handler.next(error);
      },
    ));

    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (o) => print('[API] $o'),
    ));
  }

  Future<bool> _refreshToken() async {
    try {
      final refresh = await _storage.read(key: AppConstants.refreshTokenKey);
      if (refresh == null) return false;

      final response = await _dio.post(ApiEndpoints.tokenRefresh, data: {
        'refresh': refresh,
      });

      final newToken = response.data['access'];
      await _storage.write(key: AppConstants.tokenKey, value: newToken);
      return true;
    } catch (_) {
      await _storage.deleteAll();
      return false;
    }
  }

  // ─── Auth ──────────────────────────────────────────────
  Future<TokenPair> login(LoginRequest req) async {
    final response = await _dio.post(ApiEndpoints.login, data: req.toJson());
    return TokenPair.fromJson(response.data);
  }

  Future<UserProfile> register(RegisterRequest req) async {
    final response = await _dio.post(ApiEndpoints.register, data: req.toJson());
    return UserProfile.fromJson(response.data);
  }

  Future<void> logout(String refresh) async {
    await _dio.post(ApiEndpoints.logout, data: {'refresh': refresh});
  }

  // ─── User ──────────────────────────────────────────────
  Future<UserProfile> getMe() async {
    final response = await _dio.get(ApiEndpoints.me);
    return UserProfile.fromJson(response.data);
  }

  Future<UserProfile> updateMe(Map<String, dynamic> data) async {
    final response = await _dio.patch(ApiEndpoints.me, data: data);
    return UserProfile.fromJson(response.data);
  }

  Future<Map<String, dynamic>> getMyProgress() async {
    final response = await _dio.get(ApiEndpoints.myProgress);
    return response.data as Map<String, dynamic>;
  }

  // ─── Camps ─────────────────────────────────────────────
  Future<PaginatedResult<Camp>> getCamps({int page = 1, String? search}) async {
    final response = await _dio.get(ApiEndpoints.camps, queryParameters: {
      'page': page,
      if (search != null && search.isNotEmpty) 'search': search,
    });
    final data = response.data as Map<String, dynamic>;
    return PaginatedResult<Camp>(
      count: data['count'] ?? 0,
      next: data['next'],
      previous: data['previous'],
      results: (data['results'] as List).map((e) => Camp.fromJson(e)).toList(),
    );
  }

  Future<CampDetail> getCamp(String id) async {
    final response = await _dio.get(ApiEndpoints.campDetail(id));
    return CampDetail.fromJson(response.data);
  }

  Future<Camp> createCamp(Map<String, dynamic> data) async {
    final response = await _dio.post(ApiEndpoints.camps, data: data);
    return Camp.fromJson(response.data);
  }

  Future<CampDetail> updateCamp(String id, Map<String, dynamic> data) async {
    final response = await _dio.patch(ApiEndpoints.campDetail(id), data: data);
    return CampDetail.fromJson(response.data);
  }

  Future<void> deleteCamp(String id) async {
    await _dio.delete(ApiEndpoints.campDetail(id));
  }

  Future<void> assignFacilitator(String campId, String userId) async {
    await _dio.post(ApiEndpoints.campFacilitators(campId), data: {'user_id': userId});
  }

  // ─── Courses ───────────────────────────────────────────
  Future<PaginatedResult<Course>> getCourses({
    int page = 1,
    String? search,
    String? category,
  }) async {
    final response = await _dio.get(ApiEndpoints.courses, queryParameters: {
      'page': page,
      if (search != null && search.isNotEmpty) 'search': search,
      if (category != null) 'category': category,
    });
    final data = response.data as Map<String, dynamic>;
    return PaginatedResult<Course>(
      count: data['count'] ?? 0,
      next: data['next'],
      previous: data['previous'],
      results: (data['results'] as List).map((e) => Course.fromJson(e)).toList(),
    );
  }

  Future<CourseDetail> getCourse(String id) async {
    final response = await _dio.get(ApiEndpoints.courseDetail(id));
    return CourseDetail.fromJson(response.data);
  }

  Future<Course> createCourse(Map<String, dynamic> data) async {
    final response = await _dio.post(ApiEndpoints.courses, data: data);
    return Course.fromJson(response.data);
  }

  Future<Course> updateCourse(String id, Map<String, dynamic> data) async {
    final response = await _dio.patch(ApiEndpoints.courseDetail(id), data: data);
    return Course.fromJson(response.data);
  }

  Future<void> deleteCourse(String id) async {
    await _dio.delete(ApiEndpoints.courseDetail(id));
  }

  // ─── Lessons ───────────────────────────────────────────
  Future<PaginatedResult<Lesson>> getLessons(String courseId, {int page = 1}) async {
    final response = await _dio.get(ApiEndpoints.courseLessons(courseId),
        queryParameters: {'page': page});
    final data = response.data as Map<String, dynamic>;
    return PaginatedResult<Lesson>(
      count: data['count'] ?? 0,
      next: data['next'],
      previous: data['previous'],
      results: (data['results'] as List).map((e) => Lesson.fromJson(e)).toList(),
    );
  }

  Future<Lesson> getLesson(String id) async {
    final response = await _dio.get(ApiEndpoints.lessonDetail(id));
    return Lesson.fromJson(response.data);
  }

  Future<Lesson> createLesson(String courseId, Map<String, dynamic> data) async {
    final response = await _dio.post(ApiEndpoints.courseLessons(courseId), data: data);
    return Lesson.fromJson(response.data);
  }

  Future<Map<String, dynamic>> downloadLesson(String id) async {
    final response = await _dio.get(ApiEndpoints.lessonDownload(id));
    return response.data as Map<String, dynamic>;
  }

  // ─── Quizzes ───────────────────────────────────────────
  Future<Quiz?> getLessonQuiz(String lessonId) async {
    final response = await _dio.get(ApiEndpoints.lessonQuiz(lessonId));
    final data = response.data as Map<String, dynamic>;
    final results = data['results'] as List?;
    if (results != null && results.isNotEmpty) {
      return Quiz.fromJson(results.first as Map<String, dynamic>);
    }
    return null;
  }

  Future<QuizResult> submitQuiz(
    String quizId,
    Map<String, String> answers,
    String submissionUid,
  ) async {
    final response = await _dio.post(
      ApiEndpoints.quizSubmit(quizId),
      data: {'answers': answers, 'submission_uid': submissionUid},
    );
    return QuizResult.fromJson(response.data);
  }

  Future<List<QuizResult>> getMyQuizResults() async {
    final response = await _dio.get(ApiEndpoints.myQuizResults);
    return (response.data['results'] as List)
        .map((e) => QuizResult.fromJson(e))
        .toList();
  }

  // ─── Gamification ──────────────────────────────────────
  Future<PaginatedResult<UserBadge>> getBadges({int page = 1}) async {
    final response = await _dio.get(ApiEndpoints.badges, queryParameters: {'page': page});
    final data = response.data as Map<String, dynamic>;
    return PaginatedResult<UserBadge>(
      count: data['count'] ?? 0,
      next: data['next'],
      previous: data['previous'],
      results: (data['results'] as List).map((e) => UserBadge.fromJson(e)).toList(),
    );
  }

  Future<Map<String, dynamic>> getLeaderboard() async {
    final response = await _dio.get(ApiEndpoints.leaderboard);
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getPoints() async {
    final response = await _dio.get(ApiEndpoints.points);
    return response.data as Map<String, dynamic>;
  }

  // ─── Analytics ─────────────────────────────────────────
  Future<Map<String, dynamic>> getPlatformAnalytics() async {
    final response = await _dio.get(ApiEndpoints.platformAnalytics);
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getCampAnalytics(String campId) async {
    final response = await _dio.get(ApiEndpoints.campAnalytics(campId));
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getCourseAnalytics(String courseId) async {
    final response = await _dio.get(ApiEndpoints.courseAnalytics(courseId));
    return response.data as Map<String, dynamic>;
  }

  // ─── Devices ───────────────────────────────────────────
  Future<DeviceRegister> registerDevice(DeviceRegister device) async {
    final response = await _dio.post(ApiEndpoints.deviceRegister, data: device.toJson());
    return DeviceRegister(
      id: response.data['id'],
      deviceIdentifier: device.deviceIdentifier,
      deviceType: device.deviceType,
      deviceName: device.deviceName,
    );
  }

  Future<void> syncData(Map<String, dynamic> payload) async {
    await _dio.post(ApiEndpoints.deviceSync, data: payload);
  }

  Future<Map<String, dynamic>> getUpdates() async {
    final response = await _dio.get(ApiEndpoints.deviceUpdates);
    return response.data as Map<String, dynamic>;
  }

  // ─── Admin ─────────────────────────────────────────────
  Future<PaginatedResult<AdminUser>> getAdminUsers({
    int page = 1,
    String? role,
    bool? isSuspended,
    String? camp,
    String? search,
  }) async {
    final response = await _dio.get(ApiEndpoints.adminUsers, queryParameters: {
      'page': page,
      if (role != null) 'role': role,
      if (isSuspended != null) 'is_suspended': isSuspended,
      if (camp != null) 'camp': camp,
      if (search != null) 'search': search,
    });
    final data = response.data as Map<String, dynamic>;
    return PaginatedResult<AdminUser>(
      count: data['count'] ?? 0,
      next: data['next'],
      previous: data['previous'],
      results: (data['results'] as List).map((e) => AdminUser.fromJson(e)).toList(),
    );
  }

  Future<void> toggleSuspendUser(String userId) async {
    await _dio.post(ApiEndpoints.suspendUser(userId));
  }

  Future<void> createFacilitator(Map<String, dynamic> data) async {
    await _dio.post(ApiEndpoints.adminFacilitators, data: data);
  }
}
