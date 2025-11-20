import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/models/user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/sync_provider.dart';
import '../../widgets/common/app_card.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          if (user != null) ...[
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.person, color: AppColors.primary),
                title: Text(
                  'Profil',
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  user.email,
                  style: AppTextStyles.bodyMedium,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.sync, color: AppColors.primary),
              title: Text(
                'Sinkronisasi',
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                'Sinkronkan data dengan server',
                style: AppTextStyles.bodySmall,
              ),
              onTap: () async {
                final syncService = ref.read(syncServiceProvider);
                await syncService.syncAll();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Sinkronisasi selesai')),
                  );
                }
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (user?.role == UserRole.owner) ...[
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.people, color: AppColors.primary),
                title: Text(
                  'Kelola Staff',
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Fitur Staff Management akan segera hadir')),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.logout, color: AppColors.error),
              title: Text(
                'Keluar',
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.error,
                ),
              ),
              onTap: () async {
                await ref.read(authStateProvider.notifier).logout();
              },
            ),
          ),
        ],
      ),
    );
  }
}

