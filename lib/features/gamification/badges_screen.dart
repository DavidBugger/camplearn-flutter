// lib/features/gamification/badges_screen.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_theme.dart';
import '../../core/models/models.dart';
import '../../core/services/auth_provider.dart';
import '../../core/widgets/course_card.dart';

class BadgesScreen extends StatefulWidget {
  const BadgesScreen({super.key});

  @override
  State<BadgesScreen> createState() => _BadgesScreenState();
}

class _BadgesScreenState extends State<BadgesScreen> {
  List<UserBadge> _badges = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final api = context.read<AuthProvider>().apiService;
      final result = await api.getBadges();
      if (mounted) setState(() { _badges = result.results; _loading = false; });
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Badges'),
        automaticallyImplyLeading: false,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _badges.isEmpty
              ? const EmptyState(
                  icon: Icons.military_tech_outlined,
                  title: 'No badges yet',
                  subtitle: 'Complete courses and quizzes to earn badges',
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.all(20),
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Stats header
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [AppColors.primaryDark, AppColors.primary],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.military_tech_rounded,
                                      color: Colors.white, size: 40),
                                    const SizedBox(width: 16),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${_badges.length}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 32,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const Text('Badges Earned',
                                          style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: 14,
                                          )),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                              const SectionHeader(title: 'Earned Badges'),
                              const SizedBox(height: 12),
                            ],
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        sliver: SliverGrid(
                          delegate: SliverChildBuilderDelegate(
                            (_, i) => _BadgeCard(userBadge: _badges[i]),
                            childCount: _badges.length,
                          ),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.9,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                        ),
                      ),
                      const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
                    ],
                  ),
                ),
    );
  }
}

class _BadgeCard extends StatelessWidget {
  final UserBadge userBadge;
  const _BadgeCard({required this.userBadge});

  @override
  Widget build(BuildContext context) {
    final badge = userBadge.badge;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8F0EE)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Badge icon
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3CD),
              shape: BoxShape.circle,
            ),
            child: badge.iconUrl != null
                ? ClipOval(
                    child: CachedNetworkImage(
                      imageUrl: badge.iconUrl!,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) =>
                          const Icon(Icons.military_tech_rounded,
                            color: Color(0xFFFFAB00), size: 36),
                    ),
                  )
                : const Icon(Icons.military_tech_rounded,
                    color: Color(0xFFFFAB00), size: 36),
          ),
          const SizedBox(height: 12),
          Text(badge.name,
            style: AppTextStyles.cardTitle,
            textAlign: TextAlign.center,
            maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          if (badge.description != null)
            Text(badge.description!,
              style: AppTextStyles.cardSubtitle,
              textAlign: TextAlign.center,
              maxLines: 2, overflow: TextOverflow.ellipsis),
          const Spacer(),
          Text(
            'Earned ${_formatDate(userBadge.awardedAt)}',
            style: const TextStyle(
              fontSize: 10, color: AppColors.textHint,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
