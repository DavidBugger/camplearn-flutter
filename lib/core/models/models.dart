// lib/core/models/models.dart
// All API models based on CampLearn OpenAPI spec

// ─── Enums ───────────────────────────────────────────────
enum UserRole { student, facilitator, admin, system_admin }

extension UserRoleExt on UserRole {
  String get label {
    switch (this) {
      case UserRole.student: return 'Student';
      case UserRole.facilitator: return 'Facilitator';
      case UserRole.admin: return 'Camp Admin';
      case UserRole.system_admin: return 'System Admin';
    }
  }

  String get value {
    switch (this) {
      case UserRole.student: return 'student';
      case UserRole.facilitator: return 'facilitator';
      case UserRole.admin: return 'admin';
      case UserRole.system_admin: return 'system_admin';
    }
  }

  static UserRole fromString(String s) {
    switch (s) {
      case 'facilitator': return UserRole.facilitator;
      case 'admin': return UserRole.admin;
      case 'system_admin': return UserRole.system_admin;
      default: return UserRole.student;
    }
  }
}

enum ContentType { video, audio, text }

extension ContentTypeExt on ContentType {
  String get value {
    switch (this) {
      case ContentType.video: return 'video';
      case ContentType.audio: return 'audio';
      case ContentType.text: return 'text';
    }
  }

  static ContentType fromString(String s) {
    switch (s) {
      case 'audio': return ContentType.audio;
      case 'text': return ContentType.text;
      default: return ContentType.video;
    }
  }
}

enum DeviceType { android, ios, web, hub }

extension DeviceTypeExt on DeviceType {
  String get value {
    switch (this) {
      case DeviceType.android: return 'android';
      case DeviceType.ios: return 'ios';
      case DeviceType.web: return 'web';
      case DeviceType.hub: return 'hub';
    }
  }
}

// ─── Auth Models ─────────────────────────────────────────
class TokenPair {
  final String access;
  final String refresh;

  const TokenPair({required this.access, required this.refresh});

  factory TokenPair.fromJson(Map<String, dynamic> json) => TokenPair(
    access: json['access'] ?? '',
    refresh: json['refresh'] ?? '',
  );
}

class LoginRequest {
  final String email;
  final String password;

  const LoginRequest({required this.email, required this.password});

  Map<String, dynamic> toJson() => {'email': email, 'password': password};
}

class RegisterRequest {
  final String email;
  final String username;
  final String name;
  final String phone;
  final UserRole role;
  final String? camp;
  final String password;
  final String passwordConfirm;

  const RegisterRequest({
    required this.email,
    required this.username,
    required this.name,
    this.phone = '',
    this.role = UserRole.student,
    this.camp,
    required this.password,
    required this.passwordConfirm,
  });

  Map<String, dynamic> toJson() => {
    'email': email,
    'username': username,
    'name': name,
    if (phone.isNotEmpty) 'phone': phone,
    'role': role.value,
    if (camp != null) 'camp': camp,
    'password': password,
    'password_confirm': passwordConfirm,
  };
}

// ─── User Models ─────────────────────────────────────────
class UserProfile {
  final String id;
  final String email;
  final String username;
  final String? name;
  final String? phone;
  final UserRole role;
  final String? camp;
  final String campName;
  final DateTime dateJoined;

  const UserProfile({
    required this.id,
    required this.email,
    required this.username,
    this.name,
    this.phone,
    required this.role,
    this.camp,
    required this.campName,
    required this.dateJoined,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    id: json['id'] ?? '',
    email: json['email'] ?? '',
    username: json['username'] ?? '',
    name: json['name'],
    phone: json['phone'],
    role: UserRoleExt.fromString(json['role'] ?? 'student'),
    camp: json['camp'],
    campName: json['camp_name'] ?? '',
    dateJoined: DateTime.tryParse(json['date_joined'] ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'username': username,
    if (name != null) 'name': name,
    if (phone != null) 'phone': phone,
    'role': role.value,
    if (camp != null) 'camp': camp,
    'camp_name': campName,
    'date_joined': dateJoined.toIso8601String(),
  };

  String get displayName => name?.isNotEmpty == true ? name! : username;
  bool get isAdmin => role == UserRole.admin || role == UserRole.system_admin;
  bool get isFacilitator => role == UserRole.facilitator || isAdmin;
}

class AdminUser {
  final String id;
  final String email;
  final String username;
  final String? name;
  final String? phone;
  final UserRole role;
  final String? camp;
  final bool isSuspended;
  final DateTime dateJoined;

  const AdminUser({
    required this.id,
    required this.email,
    required this.username,
    this.name,
    this.phone,
    required this.role,
    this.camp,
    required this.isSuspended,
    required this.dateJoined,
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) => AdminUser(
    id: json['id'] ?? '',
    email: json['email'] ?? '',
    username: json['username'] ?? '',
    name: json['name'],
    phone: json['phone'],
    role: UserRoleExt.fromString(json['role'] ?? 'student'),
    camp: json['camp'],
    isSuspended: json['is_suspended'] ?? false,
    dateJoined: DateTime.tryParse(json['date_joined'] ?? '') ?? DateTime.now(),
  );

  String get displayName => name?.isNotEmpty == true ? name! : username;
}

// ─── Camp Models ─────────────────────────────────────────
class Camp {
  final String id;
  final String name;
  final String? location;
  final String? state;
  final String? country;
  final DateTime createdAt;
  final String userCount;

  const Camp({
    required this.id,
    required this.name,
    this.location,
    this.state,
    this.country,
    required this.createdAt,
    required this.userCount,
  });

  factory Camp.fromJson(Map<String, dynamic> json) => Camp(
    id: json['id'] ?? '',
    name: json['name'] ?? '',
    location: json['location'],
    state: json['state'],
    country: json['country'],
    createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    userCount: json['user_count']?.toString() ?? '0',
  );
}

class CampDetail extends Camp {
  final String facilitators;

  const CampDetail({
    required super.id,
    required super.name,
    super.location,
    super.state,
    super.country,
    required super.createdAt,
    required super.userCount,
    required this.facilitators,
  });

  factory CampDetail.fromJson(Map<String, dynamic> json) => CampDetail(
    id: json['id'] ?? '',
    name: json['name'] ?? '',
    location: json['location'],
    state: json['state'],
    country: json['country'],
    createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    userCount: json['user_count']?.toString() ?? '0',
    facilitators: json['facilitators']?.toString() ?? '',
  );
}

// ─── Course Models ────────────────────────────────────────
class Course {
  final String id;
  final String title;
  final String? description;
  final String? category;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String lessonCount;

  const Course({
    required this.id,
    required this.title,
    this.description,
    this.category,
    required this.createdAt,
    required this.updatedAt,
    required this.lessonCount,
  });

  factory Course.fromJson(Map<String, dynamic> json) => Course(
    id: json['id'] ?? '',
    title: json['title'] ?? '',
    description: json['description'],
    category: json['category'],
    createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
    lessonCount: json['lesson_count']?.toString() ?? '0',
  );
}

class CourseDetail extends Course {
  final List<Lesson> lessons;

  const CourseDetail({
    required super.id,
    required super.title,
    super.description,
    super.category,
    required super.createdAt,
    required super.updatedAt,
    required super.lessonCount,
    required this.lessons,
  });

  factory CourseDetail.fromJson(Map<String, dynamic> json) => CourseDetail(
    id: json['id'] ?? '',
    title: json['title'] ?? '',
    description: json['description'],
    category: json['category'],
    createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
    lessonCount: json['lesson_count']?.toString() ?? '0',
    lessons: (json['lessons'] as List<dynamic>? ?? [])
        .map((l) => Lesson.fromJson(l as Map<String, dynamic>))
        .toList(),
  );
}

// ─── Lesson Models ────────────────────────────────────────
class Lesson {
  final String id;
  final String course;
  final String title;
  final ContentType contentType;
  final String? contentUrl;
  final String? contentText;
  final int? duration;
  final int order;
  final DateTime createdAt;

  const Lesson({
    required this.id,
    required this.course,
    required this.title,
    required this.contentType,
    this.contentUrl,
    this.contentText,
    this.duration,
    this.order = 0,
    required this.createdAt,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) => Lesson(
    id: json['id'] ?? '',
    course: json['course'] ?? '',
    title: json['title'] ?? '',
    contentType: ContentTypeExt.fromString(json['content_type'] ?? 'text'),
    contentUrl: json['content_url'],
    contentText: json['content_text'],
    duration: json['duration'],
    order: json['order'] ?? 0,
    createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
  );

  String get durationLabel {
    if (duration == null) return '';
    if (duration! < 60) return '${duration}m';
    return '${duration! ~/ 60}h ${duration! % 60}m';
  }
}

// ─── Quiz Models ─────────────────────────────────────────
class Question {
  final String id;
  final String questionText;
  final String optionA;
  final String optionB;
  final String? optionC;
  final String? optionD;
  final String correctAnswer;

  const Question({
    required this.id,
    required this.questionText,
    required this.optionA,
    required this.optionB,
    this.optionC,
    this.optionD,
    required this.correctAnswer,
  });

  factory Question.fromJson(Map<String, dynamic> json) => Question(
    id: json['id'] ?? '',
    questionText: json['question_text'] ?? '',
    optionA: json['option_a'] ?? '',
    optionB: json['option_b'] ?? '',
    optionC: json['option_c'],
    optionD: json['option_d'],
    correctAnswer: json['correct_answer'] ?? 'a',
  );

  Map<String, String> get options {
    final opts = <String, String>{'a': optionA, 'b': optionB};
    if (optionC != null) opts['c'] = optionC!;
    if (optionD != null) opts['d'] = optionD!;
    return opts;
  }
}

class Quiz {
  final String id;
  final String lesson;
  final String title;
  final int totalQuestions;
  final DateTime createdAt;
  final List<Question> questions;

  const Quiz({
    required this.id,
    required this.lesson,
    required this.title,
    required this.totalQuestions,
    required this.createdAt,
    required this.questions,
  });

  factory Quiz.fromJson(Map<String, dynamic> json) => Quiz(
    id: json['id'] ?? '',
    lesson: json['lesson'] ?? '',
    title: json['title'] ?? '',
    totalQuestions: json['total_questions'] ?? 0,
    createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    questions: (json['questions'] as List<dynamic>? ?? [])
        .map((q) => Question.fromJson(q as Map<String, dynamic>))
        .toList(),
  );
}

class QuizResult {
  final String id;
  final String quiz;
  final String quizTitle;
  final int score;
  final int total;
  final String percentage;
  final DateTime submittedAt;

  const QuizResult({
    required this.id,
    required this.quiz,
    required this.quizTitle,
    required this.score,
    required this.total,
    required this.percentage,
    required this.submittedAt,
  });

  factory QuizResult.fromJson(Map<String, dynamic> json) => QuizResult(
    id: json['id'] ?? '',
    quiz: json['quiz'] ?? '',
    quizTitle: json['quiz_title'] ?? '',
    score: json['score'] ?? 0,
    total: json['total'] ?? 0,
    percentage: json['percentage'] ?? '0%',
    submittedAt: DateTime.tryParse(json['submitted_at'] ?? '') ?? DateTime.now(),
  );

  double get percentageDouble {
    final val = percentage.replaceAll('%', '').trim();
    return double.tryParse(val) ?? 0.0;
  }
}

// ─── Gamification Models ──────────────────────────────────
class Badge {
  final String id;
  final String name;
  final String? description;
  final String? iconUrl;
  final String? criteria;

  const Badge({
    required this.id,
    required this.name,
    this.description,
    this.iconUrl,
    this.criteria,
  });

  factory Badge.fromJson(Map<String, dynamic> json) => Badge(
    id: json['id'] ?? '',
    name: json['name'] ?? '',
    description: json['description'],
    iconUrl: json['icon_url'],
    criteria: json['criteria'],
  );
}

class UserBadge {
  final String id;
  final Badge badge;
  final DateTime awardedAt;

  const UserBadge({
    required this.id,
    required this.badge,
    required this.awardedAt,
  });

  factory UserBadge.fromJson(Map<String, dynamic> json) => UserBadge(
    id: json['id'] ?? '',
    badge: Badge.fromJson(json['badge'] as Map<String, dynamic>),
    awardedAt: DateTime.tryParse(json['awarded_at'] ?? '') ?? DateTime.now(),
  );
}

// ─── Device Models ────────────────────────────────────────
class DeviceRegister {
  final String? id;
  final String deviceIdentifier;
  final DeviceType deviceType;
  final String? deviceName;

  const DeviceRegister({
    this.id,
    required this.deviceIdentifier,
    required this.deviceType,
    this.deviceName,
  });

  Map<String, dynamic> toJson() => {
    'device_identifier': deviceIdentifier,
    'device_type': deviceType.value,
    if (deviceName != null) 'device_name': deviceName,
  };
}

// ─── Pagination ───────────────────────────────────────────
class PaginatedResult<T> {
  final int count;
  final String? next;
  final String? previous;
  final List<T> results;

  const PaginatedResult({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  bool get hasMore => next != null;
}
