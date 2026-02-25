// lib/core/utils/app_router.dart
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/courses/courses_screen.dart';
import '../../features/courses/course_detail_screen.dart';
import '../../features/lessons/lesson_screen.dart';
import '../../features/quizzes/quiz_screen.dart';
import '../../features/quizzes/quiz_result_screen.dart';
import '../../features/gamification/badges_screen.dart';
import '../../features/gamification/leaderboard_screen.dart';
import '../../features/camps/camps_screen.dart';
import '../../features/camps/camp_detail_screen.dart';
import '../../features/admin/admin_users_screen.dart';
import '../../features/admin/admin_dashboard_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/sync/sync_screen.dart';
import '../shell/main_shell.dart';
import '../services/auth_provider.dart';

final appRouter = GoRouter(
  initialLocation: '/courses',
  redirect: (context, state) {
    final auth = context.read<AuthProvider>();
    final isAuth = auth.isAuthenticated;
    final isAuthRoute = state.matchedLocation.startsWith('/auth');

    if (auth.state.status == AuthStatus.unknown) return null;
    if (!isAuth && !isAuthRoute) return '/auth/login';
    if (isAuth && isAuthRoute) return '/courses';
    return null;
  },
  routes: [
    GoRoute(
      path: '/auth/login',
      builder: (c, s) => const LoginScreen(),
    ),
    GoRoute(
      path: '/auth/register',
      builder: (c, s) => const RegisterScreen(),
    ),
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(
          path: '/courses',
          builder: (c, s) => const CoursesScreen(),
          routes: [
            GoRoute(
              path: ':courseId',
              builder: (c, s) => CourseDetailScreen(
                courseId: s.pathParameters['courseId']!,
              ),
              routes: [
                GoRoute(
                  path: 'lessons/:lessonId',
                  builder: (c, s) => LessonScreen(
                    lessonId: s.pathParameters['lessonId']!,
                    courseId: s.pathParameters['courseId']!,
                  ),
                  routes: [
                    GoRoute(
                      path: 'quiz',
                      builder: (c, s) => QuizScreen(
                        lessonId: s.pathParameters['lessonId']!,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/badges',
          builder: (c, s) => const BadgesScreen(),
        ),
        GoRoute(
          path: '/leaderboard',
          builder: (c, s) => const LeaderboardScreen(),
        ),
        GoRoute(
          path: '/camps',
          builder: (c, s) => const CampsScreen(),
          routes: [
            GoRoute(
              path: ':campId',
              builder: (c, s) => CampDetailScreen(
                campId: s.pathParameters['campId']!,
              ),
            ),
          ],
        ),
        GoRoute(
          path: '/admin',
          builder: (c, s) => const AdminDashboardScreen(),
          routes: [
            GoRoute(
              path: 'users',
              builder: (c, s) => const AdminUsersScreen(),
            ),
          ],
        ),
        GoRoute(
          path: '/profile',
          builder: (c, s) => const ProfileScreen(),
        ),
        GoRoute(
          path: '/sync',
          builder: (c, s) => const SyncScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '/quiz-result',
      builder: (c, s) => QuizResultScreen(
        result: s.extra as dynamic,
      ),
    ),
  ],
);
