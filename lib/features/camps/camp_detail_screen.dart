// lib/features/camps/camp_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_theme.dart';
import '../../core/models/models.dart';
import '../../core/services/auth_provider.dart';
import '../../core/widgets/course_card.dart';

class CampDetailScreen extends StatefulWidget {
  final String campId;
  const CampDetailScreen({super.key, required this.campId});

  @override
  State<CampDetailScreen> createState() => _CampDetailScreenState();
}

class _CampDetailScreenState extends State<CampDetailScreen> {
  CampDetail? _camp;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final api = context.read<AuthProvider>().apiService;
      final camp = await api.getCamp(widget.campId);
      if (mounted) setState(() { _camp = camp; _loading = false; });
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(appBar: AppBar(leading: BackButton()),
        body: const Center(child: CircularProgressIndicator()));
    }

    final camp = _camp;
    if (camp == null) {
      return Scaffold(appBar: AppBar(leading: BackButton()),
        body: const Center(child: Text('Camp not found')));
    }

    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(camp.name),
        actions: [
          if (user?.isAdmin == true)
            IconButton(
              icon: const Icon(Icons.person_add_outlined),
              onPressed: () => _showAssignFacilitator(context),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero card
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 52, height: 52,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.holiday_village_rounded,
                          color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(camp.name,
                              style: const TextStyle(color: Colors.white,
                                fontSize: 20, fontWeight: FontWeight.w700)),
                            if (camp.location != null)
                              Text(
                                [camp.location, camp.state, camp.country]
                                    .where((e) => e != null && e.isNotEmpty)
                                    .join(', '),
                                style: const TextStyle(color: Colors.white70, fontSize: 12),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _StatChip(
                        icon: Icons.people_outline,
                        label: '${camp.userCount} Members',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const SectionHeader(title: 'Camp Details'),
            const SizedBox(height: 16),

            _InfoRow(icon: Icons.location_city_outlined,
              label: 'Location', value: camp.location ?? 'N/A'),
            const SizedBox(height: 12),
            _InfoRow(icon: Icons.map_outlined,
              label: 'State', value: camp.state ?? 'N/A'),
            const SizedBox(height: 12),
            _InfoRow(icon: Icons.flag_outlined,
              label: 'Country', value: camp.country ?? 'N/A'),
            const SizedBox(height: 12),
            _InfoRow(icon: Icons.calendar_today_outlined,
              label: 'Created',
              value: '${camp.createdAt.day}/${camp.createdAt.month}/${camp.createdAt.year}'),
          ],
        ),
      ),
    );
  }

  void _showAssignFacilitator(BuildContext context) {
    final idCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Assign Facilitator'),
        content: TextField(
          controller: idCtrl,
          decoration: const InputDecoration(hintText: 'User ID (UUID)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final api = context.read<AuthProvider>().apiService;
              await api.assignFacilitator(widget.campId, idCtrl.text.trim());
              if (context.mounted) {
                Navigator.pop(ctx);
                _load();
              }
            },
            child: const Text('Assign'),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _StatChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 12,
            fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.primary, size: 18),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTextStyles.cardSubtitle),
            Text(value, style: AppTextStyles.cardTitle),
          ],
        ),
      ],
    );
  }
}
