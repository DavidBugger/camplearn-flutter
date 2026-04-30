// lib/features/gamification/leaderboard_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_theme.dart';
import '../../core/services/auth_provider.dart';
import '../../core/widgets/course_card.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  List<Map<String, dynamic>> _entries = [];
  Map<String, dynamic>? _myPoints;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final api = context.read<AuthProvider>().apiService;
      final results = await Future.wait([
        api.getLeaderboard(),
        api.getPoints(),
      ]);
      if (mounted) {
        final lb = results[0];
        final pts = results[1];
        setState(() {
          _entries = (lb['results'] as List? ?? lb['leaderboard'] as List? ?? [])
              .cast<Map<String, dynamic>>();
          _myPoints = pts;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Leaderboard'),
        automaticallyImplyLeading: false,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          // My points card
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFF8C42), Color(0xFFFFAB70)],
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
                                      Text(
                                        user?.displayName ?? 'You',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${_myPoints?['points'] ?? 0} points',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 28,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.stars_rounded,
                                  color: Colors.white, size: 48),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Top 3 podium (if we have data)
                          if (_entries.length >= 3)
                            _buildPodium(),
                          
                          if (_entries.isEmpty)
                            const EmptyState(
                              icon: Icons.leaderboard_outlined,
                              title: 'No rankings yet',
                              subtitle: 'Complete quizzes to earn points and rank up',
                            ),
                        ],
                      ),
                    ),
                  ),

                  if (_entries.isNotEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (_, i) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _LeaderboardTile(
                              rank: i + 1,
                              entry: _entries[i],
                              isMe: _entries[i]['username'] == user?.username,
                            ),
                          ),
                          childCount: _entries.length,
                        ),
                      ),
                    ),

                  const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
                ],
              ),
            ),
    );
  }

  Widget _buildPodium() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // 2nd
          Expanded(child: _PodiumItem(rank: 2, entry: _entries[1], height: 80)),
          const SizedBox(width: 8),
          // 1st
          Expanded(child: _PodiumItem(rank: 1, entry: _entries[0], height: 100)),
          const SizedBox(width: 8),
          // 3rd
          Expanded(child: _PodiumItem(rank: 3, entry: _entries[2], height: 60)),
        ],
      ),
    );
  }
}

class _PodiumItem extends StatelessWidget {
  final int rank;
  final Map<String, dynamic> entry;
  final double height;

  const _PodiumItem({required this.rank, required this.entry, required this.height});

  Color get _color {
    switch (rank) {
      case 1: return const Color(0xFFFFD700);
      case 2: return const Color(0xFFC0C0C0);
      default: return const Color(0xFFCD7F32);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Avatar
        CircleAvatar(
          radius: 22,
          backgroundColor: _color.withValues(alpha: 0.2),
          child: Text(
            (entry['name'] ?? entry['username'] ?? '?').toString()[0].toUpperCase(),
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _color),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          (entry['name'] ?? entry['username'] ?? '').toString(),
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
            color: AppColors.textPrimary),
          textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text('${entry['points'] ?? 0}',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _color)),
        const SizedBox(height: 8),
        Container(
          height: height,
          decoration: BoxDecoration(
            color: _color.withValues(alpha: 0.15),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
            border: Border.all(color: _color.withValues(alpha: 0.3)),
          ),
          child: Center(
            child: Text('$rank',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: _color)),
          ),
        ),
      ],
    );
  }
}

class _LeaderboardTile extends StatelessWidget {
  final int rank;
  final Map<String, dynamic> entry;
  final bool isMe;

  const _LeaderboardTile({required this.rank, required this.entry, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isMe ? AppColors.primary.withValues(alpha: 0.06) : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isMe ? AppColors.primary.withValues(alpha: 0.3) : const Color(0xFFE8F0EE),
          width: isMe ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text(
              '#$rank',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: rank <= 3 ? const Color(0xFFFFAB00) : AppColors.textHint,
              ),
            ),
          ),
          const SizedBox(width: 10),
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primary.withValues(alpha: 0.15),
            child: Text(
              (entry['name'] ?? entry['username'] ?? '?').toString()[0].toUpperCase(),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
                color: AppColors.primary),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${entry['name'] ?? entry['username'] ?? 'Unknown'}${isMe ? ' (You)' : ''}',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary),
                ),
                if (entry['camp_name'] != null)
                  Text(entry['camp_name'].toString(),
                    style: AppTextStyles.cardSubtitle),
              ],
            ),
          ),
          Text(
            '${entry['points'] ?? 0}',
            style: const TextStyle(
              fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.accent,
            ),
          ),
          const SizedBox(width: 4),
          const Text('pts',
            style: TextStyle(fontSize: 10, color: AppColors.textHint)),
        ],
      ),
    );
  }
}
