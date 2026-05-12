// lib/features/admin/admin_users_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_theme.dart';
import '../../core/models/models.dart';
import '../../core/services/auth_provider.dart';
import '../../core/widgets/course_card.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  List<AdminUser> _users = [];
  bool _loading = true;
  String? _roleFilter;
  bool? _suspendedFilter;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final api = context.read<AuthProvider>().apiService;
      final result = await api.getAdminUsers(
        role: _roleFilter,
        isSuspended: _suspendedFilter,
        search: _searchCtrl.text.isEmpty ? null : _searchCtrl.text,
      );
      if (mounted) setState(() { _users = result.results; _loading = false; });
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _toggleSuspend(AdminUser u) async {
    try {
      final api = context.read<AuthProvider>().apiService;
      await api.toggleSuspendUser(u.id);
      _load();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to update user')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Manage Users'),
        leading: BackButton(),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => _load(),
                  decoration: const InputDecoration(
                    hintText: 'Search users...',
                    prefixIcon: Icon(Icons.search_rounded,
                      color: AppColors.textHint, size: 20),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChip(
                        label: 'All',
                        selected: _roleFilter == null,
                        onTap: () { setState(() => _roleFilter = null); _load(); },
                      ),
                      _FilterChip(
                        label: 'Students',
                        selected: _roleFilter == 'student',
                        onTap: () { setState(() => _roleFilter = 'student'); _load(); },
                      ),
                      _FilterChip(
                        label: 'Facilitators',
                        selected: _roleFilter == 'facilitator',
                        onTap: () { setState(() => _roleFilter = 'facilitator'); _load(); },
                      ),
                      _FilterChip(
                        label: 'Admins',
                        selected: _roleFilter == 'admin',
                        onTap: () { setState(() => _roleFilter = 'admin'); _load(); },
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Suspended',
                        selected: _suspendedFilter == true,
                        color: AppColors.error,
                        onTap: () {
                          setState(() => _suspendedFilter = _suspendedFilter == true ? null : true);
                          _load();
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _users.isEmpty
                    ? const EmptyState(
                        icon: Icons.people_outline,
                        title: 'No users found',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _users.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) => _UserTile(
                          user: _users[i],
                          onSuspend: () => _toggleSuspend(_users[i]),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? c : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? c : const Color(0xFFDDE8E5)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12, fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _UserTile extends StatelessWidget {
  final AdminUser user;
  final VoidCallback onSuspend;

  const _UserTile({required this.user, required this.onSuspend});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: user.isSuspended
            ? AppColors.error.withValues(alpha: 0.03)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: user.isSuspended
              ? AppColors.error.withValues(alpha: 0.2)
              : const Color(0xFFE8F0EE),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            child: Text(
              user.displayName[0].toUpperCase(),
              style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(user.displayName,
                      style: AppTextStyles.cardTitle),
                    const SizedBox(width: 6),
                    RoleBadge(role: user.role.value),
                    if (user.isSuspended) ...[
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text('SUSPENDED',
                          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700,
                            color: AppColors.error)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(user.email, style: AppTextStyles.cardSubtitle),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded,
              color: AppColors.textHint, size: 18),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'suspend',
                child: Text(user.isSuspended ? 'Unsuspend' : 'Suspend'),
              ),
            ],
            onSelected: (val) {
              if (val == 'suspend') onSuspend();
            },
          ),
        ],
      ),
    );
  }
}
