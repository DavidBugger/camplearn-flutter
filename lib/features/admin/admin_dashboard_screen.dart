// lib/features/admin/admin_dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_theme.dart';
import '../../core/services/auth_provider.dart';
import '../../core/widgets/course_card.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  Map<String, dynamic>? _analytics;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final api = context.read<AuthProvider>().apiService;
      final data = await api.getPlatformAnalytics();
      if (mounted) setState(() { _analytics = data; _loading = false; });
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        automaticallyImplyLeading: false,
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1A2E2B), AppColors.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Platform Overview',
                            style: TextStyle(color: Colors.white70, fontSize: 12)),
                          const SizedBox(height: 4),
                          Text(
                            _analytics?['total_users']?.toString() ?? '—',
                            style: const TextStyle(
                              color: Colors.white, fontSize: 36,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Text('Total Users',
                            style: TextStyle(color: Colors.white70, fontSize: 13)),
                        ],
                      ),
                    ),
                    Container(
                      width: 56, height: 56,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.dashboard_rounded,
                        color: Colors.white, size: 28),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Stats grid
              if (!_loading && _analytics != null)
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  childAspectRatio: 1.2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  children: [
                    StatCard(
                      value: _analytics?['total_camps']?.toString() ?? '—',
                      label: 'Camps',
                      icon: Icons.holiday_village_rounded,
                      color: AppColors.primary,
                    ),
                    StatCard(
                      value: _analytics?['total_courses']?.toString() ?? '—',
                      label: 'Courses',
                      icon: Icons.school_rounded,
                      color: AppColors.student,
                    ),
                    StatCard(
                      value: _analytics?['total_lessons']?.toString() ?? '—',
                      label: 'Lessons',
                      icon: Icons.menu_book_rounded,
                      color: AppColors.facilitator,
                    ),
                    StatCard(
                      value: _analytics?['active_students']?.toString() ?? '—',
                      label: 'Active Students',
                      icon: Icons.people_rounded,
                      color: AppColors.accent,
                    ),
                  ],
                )
              else if (_loading)
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  childAspectRatio: 1.2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  children: List.generate(4, (_) => Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                  )),
                ),

              const SizedBox(height: 24),
              const SectionHeader(title: 'Quick Actions'),
              const SizedBox(height: 16),

              // Actions
              _QuickAction(
                icon: Icons.people_rounded,
                title: 'Manage Users',
                subtitle: 'View, suspend, or filter users',
                color: AppColors.student,
                onTap: () => context.go('/admin/users'),
              ),
              const SizedBox(height: 12),
              _QuickAction(
                icon: Icons.holiday_village_rounded,
                title: 'Manage Camps',
                subtitle: 'Create and manage IDP camps',
                color: AppColors.primary,
                onTap: () => context.go('/camps'),
              ),
              const SizedBox(height: 12),
              _QuickAction(
                icon: Icons.sync_rounded,
                title: 'Device Sync',
                subtitle: 'Monitor offline device syncing',
                color: AppColors.facilitator,
                onTap: () => context.go('/sync'),
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE8F0EE)),
        ),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.cardTitle),
                  Text(subtitle, style: AppTextStyles.cardSubtitle),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
              size: 14, color: AppColors.textHint),
          ],
        ),
      ),
    );
  }
}
