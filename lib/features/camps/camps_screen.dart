// lib/features/camps/camps_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_theme.dart';
import '../../core/models/models.dart';
import '../../core/services/auth_provider.dart';
import '../../core/widgets/course_card.dart';

class CampsScreen extends StatefulWidget {
  const CampsScreen({super.key});

  @override
  State<CampsScreen> createState() => _CampsScreenState();
}

class _CampsScreenState extends State<CampsScreen> {
  List<Camp> _camps = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final api = context.read<AuthProvider>().apiService;
      final result = await api.getCamps();
      if (mounted) setState(() { _camps = result.results; _loading = false; });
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
        title: const Text('Camps'),
        automaticallyImplyLeading: false,
        actions: [
          if (user?.isAdmin == true)
            IconButton(
              icon: const Icon(Icons.add_rounded),
              onPressed: () => _showCreateCamp(context),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _camps.isEmpty
              ? const EmptyState(
                  icon: Icons.holiday_village_outlined,
                  title: 'No camps yet',
                  subtitle: 'Camps will appear here',
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: _camps.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => _CampTile(
                      camp: _camps[i],
                      onTap: () => context.go('/camps/${_camps[i].id}'),
                    ),
                  ),
                ),
    );
  }

  void _showCreateCamp(BuildContext context) {
    final nameCtrl = TextEditingController();
    final locCtrl = TextEditingController();
    final stateCtrl = TextEditingController();
    final countryCtrl = TextEditingController();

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
            Text('Create Camp', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 20),
            TextField(controller: nameCtrl,
              decoration: const InputDecoration(hintText: 'Camp name')),
            const SizedBox(height: 12),
            TextField(controller: locCtrl,
              decoration: const InputDecoration(hintText: 'Location')),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: TextField(controller: stateCtrl,
                decoration: const InputDecoration(hintText: 'State'))),
              const SizedBox(width: 12),
              Expanded(child: TextField(controller: countryCtrl,
                decoration: const InputDecoration(hintText: 'Country'))),
            ]),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final api = context.read<AuthProvider>().apiService;
                  await api.createCamp({
                    'name': nameCtrl.text,
                    'location': locCtrl.text,
                    'state': stateCtrl.text,
                    'country': countryCtrl.text,
                  });
                  if (context.mounted) Navigator.pop(context);
                  _load();
                },
                child: const Text('Create Camp'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CampTile extends StatelessWidget {
  final Camp camp;
  final VoidCallback? onTap;

  const _CampTile({required this.camp, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE8F0EE)),
        ),
        child: Row(
          children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.holiday_village_rounded,
                color: AppColors.primary, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(camp.name, style: AppTextStyles.cardTitle),
                  const SizedBox(height: 4),
                  if (camp.location != null || camp.country != null)
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                          size: 12, color: AppColors.textHint),
                        const SizedBox(width: 3),
                        Text(
                          [camp.location, camp.state, camp.country]
                              .where((e) => e != null && e.isNotEmpty)
                              .join(', '),
                          style: AppTextStyles.cardSubtitle,
                        ),
                      ],
                    ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.people_outline,
                        size: 12, color: AppColors.textHint),
                      const SizedBox(width: 3),
                      Text('${camp.userCount} members',
                        style: AppTextStyles.cardSubtitle),
                    ],
                  ),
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
