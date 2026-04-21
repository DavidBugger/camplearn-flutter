// lib/features/sync/sync_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_theme.dart';
import '../../core/models/models.dart';
import '../../core/services/auth_provider.dart';
import '../../core/widgets/cl_button.dart';

class SyncScreen extends StatefulWidget {
  const SyncScreen({super.key});

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
  bool _syncing = false;
  bool _registering = false;
  String? _lastSync;
  String _syncStatus = 'Not synced';

  Future<void> _sync() async {
    setState(() { _syncing = true; _syncStatus = 'Syncing...'; });
    try {
      final api = context.read<AuthProvider>().apiService;
      await api.syncData({'timestamp': DateTime.now().toIso8601String()});
      if (mounted) {
        setState(() {
          _syncing = false;
          _lastSync = DateTime.now().toString().substring(0, 19);
          _syncStatus = 'Synced successfully';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _syncing = false;
          _syncStatus = 'Sync failed - will retry when online';
        });
      }
    }
  }

  Future<void> _registerDevice() async {
    setState(() => _registering = true);
    try {
      final api = context.read<AuthProvider>().apiService;
      await api.registerDevice(DeviceRegister(
        deviceIdentifier: 'device_${DateTime.now().millisecondsSinceEpoch}',
        deviceType: DeviceType.android,
        deviceName: 'My Device',
      ));
      if (mounted) {
        setState(() => _registering = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Device registered successfully'),
            backgroundColor: AppColors.success));
      }
    } catch (e) {
      if (mounted) setState(() => _registering = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Offline Sync'),
        leading: BackButton(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Sync status card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _syncing ? AppColors.warning : AppColors.primary,
                    _syncing ? AppColors.warning.withValues(alpha: 0.7) : AppColors.primaryDark,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Icon(
                    _syncing ? Icons.sync_rounded : Icons.cloud_done_rounded,
                    color: Colors.white, size: 48,
                  ),
                  const SizedBox(height: 12),
                  Text(_syncStatus,
                    style: const TextStyle(color: Colors.white, fontSize: 18,
                      fontWeight: FontWeight.w700)),
                  if (_lastSync != null) ...[
                    const SizedBox(height: 4),
                    Text('Last synced: $_lastSync',
                      style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                  const SizedBox(height: 20),
                  CLButton(
                    label: _syncing ? 'Syncing...' : 'Sync Now',
                    loading: _syncing,
                    onPressed: _syncing ? null : _sync,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Offline features info
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE8F0EE)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Offline Mode Features',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary)),
                  const SizedBox(height: 16),
                  ...[
                    ('Download lessons', Icons.download_rounded, AppColors.primary),
                    ('Complete quizzes offline', Icons.quiz_rounded, AppColors.student),
                    ('Track progress locally', Icons.trending_up_rounded, AppColors.success),
                    ('Auto-sync when connected', Icons.wifi_rounded, AppColors.accent),
                  ].map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            color: item.$3.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(item.$2, color: item.$3, size: 18),
                        ),
                        const SizedBox(width: 12),
                        Text(item.$1, style: const TextStyle(fontSize: 14,
                          fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
                      ],
                    ),
                  )),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Register device
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE8F0EE)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Device Registration',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary)),
                  const SizedBox(height: 8),
                  const Text(
                    'Register this device to enable offline sync and content download.',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.5),
                  ),
                  const SizedBox(height: 16),
                  CLButton(
                    label: 'Register This Device',
                    icon: Icons.phonelink_rounded,
                    loading: _registering,
                    outlined: true,
                    fullWidth: true,
                    onPressed: _registering ? null : _registerDevice,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}
