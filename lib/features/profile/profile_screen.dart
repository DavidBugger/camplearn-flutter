// lib/features/profile/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_theme.dart';
import '../../core/models/models.dart';
import '../../core/services/auth_provider.dart';
import '../../core/widgets/cl_button.dart';
import '../../core/widgets/course_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _progress;
  bool _loadingProgress = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    try {
      final api = context.read<AuthProvider>().apiService;
      final progress = await api.getMyProgress();
      if (mounted) setState(() { _progress = progress; _loadingProgress = false; });
    } catch (e) {
      if (mounted) setState(() => _loadingProgress = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Profile'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _showEditProfile(context, user),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Profile header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE8F0EE)),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                    child: Text(
                      user.displayName[0].toUpperCase(),
                      style: const TextStyle(
                        fontSize: 32, fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(user.displayName,
                    style: Theme.of(context).textTheme.headlineLarge),
                  const SizedBox(height: 4),
                  Text(user.email,
                    style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      RoleBadge(role: user.role.value),
                      if (user.campName.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.holiday_village_outlined,
                                size: 10, color: AppColors.textSecondary),
                              const SizedBox(width: 3),
                              Text(user.campName,
                                style: const TextStyle(
                                  fontSize: 10, color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                )),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Progress stats
            if (!_loadingProgress && _progress != null) ...[
              const SectionHeader(title: 'Learning Progress'),
              const SizedBox(height: 12),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                childAspectRatio: 1.3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  StatCard(
                    value: '${_progress?['courses_enrolled'] ?? 0}',
                    label: 'Enrolled',
                    icon: Icons.school_rounded,
                    color: AppColors.student,
                  ),
                  StatCard(
                    value: '${_progress?['lessons_completed'] ?? 0}',
                    label: 'Lessons Done',
                    icon: Icons.check_circle_rounded,
                    color: AppColors.success,
                  ),
                  StatCard(
                    value: '${_progress?['quizzes_taken'] ?? 0}',
                    label: 'Quizzes Taken',
                    icon: Icons.quiz_rounded,
                    color: AppColors.facilitator,
                  ),
                  StatCard(
                    value: '${_progress?['avg_score'] ?? 0}%',
                    label: 'Avg Score',
                    icon: Icons.trending_up_rounded,
                    color: AppColors.accent,
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],

            // Settings
            const SectionHeader(title: 'Settings'),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE8F0EE)),
              ),
              child: Column(
                children: [
                  _SettingsTile(
                    icon: Icons.sync_rounded,
                    title: 'Offline Sync',
                    subtitle: 'Manage device sync',
                    onTap: () {},
                  ),
                  const Divider(height: 1, indent: 52),
                  _SettingsTile(
                    icon: Icons.notifications_outlined,
                    title: 'Notifications',
                    subtitle: 'Configure alerts',
                    onTap: () {},
                  ),
                  const Divider(height: 1, indent: 52),
                  _SettingsTile(
                    icon: Icons.info_outline,
                    title: 'About',
                    subtitle: 'CampLearn v1.0.0',
                    onTap: () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Logout
            CLButton(
              label: 'Sign Out',
              outlined: true,
              icon: Icons.logout_rounded,
              fullWidth: true,
              color: AppColors.error,
              onPressed: () async {
                await context.read<AuthProvider>().logout();
              },
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  void _showEditProfile(BuildContext context, UserProfile user) {
    final nameCtrl = TextEditingController(text: user.name);
    final phoneCtrl = TextEditingController(text: user.phone);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(24, 24, 24,
          MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Edit Profile', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 20),
            TextField(controller: nameCtrl,
              decoration: const InputDecoration(hintText: 'Full name')),
            const SizedBox(height: 12),
            TextField(controller: phoneCtrl,
              decoration: const InputDecoration(hintText: 'Phone number'),
              keyboardType: TextInputType.phone),
            const SizedBox(height: 20),
            CLButton(
              label: 'Save Changes',
              fullWidth: true,
              onPressed: () async {
                final api = context.read<AuthProvider>().apiService;
                await api.updateMe({
                  'name': nameCtrl.text,
                  'phone': phoneCtrl.text,
                });
                if (context.mounted) Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textSecondary, size: 20),
      title: Text(title, style: AppTextStyles.cardTitle),
      subtitle: Text(subtitle, style: AppTextStyles.cardSubtitle),
      trailing: const Icon(Icons.arrow_forward_ios_rounded,
        size: 12, color: AppColors.textHint),
      onTap: onTap,
    );
  }
}
