import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/user.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/sync_status_indicator.dart';
import '../../widgets/common/app_card.dart';
import '../../widgets/common/app_button.dart';
import '../products/product_list_screen.dart';
import '../pos/pos_screen.dart';
import '../reports/stock_card_screen.dart';
import '../settings/settings_screen.dart';
import '../stock/stock_in_screen.dart';
import '../../../core/utils/currency_formatter.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  NavItem _currentNav = NavItem.home;

  void _onNavTap(NavItem item) {
    setState(() {
      _currentNav = item;
    });
  }

  Widget _buildCurrentScreen() {
    switch (_currentNav) {
      case NavItem.home:
        return const HomeContent();
      case NavItem.products:
        return const ProductListScreen();
      case NavItem.pos:
        return const PosScreen();
      case NavItem.reports:
        return const StockCardScreen();
      case NavItem.settings:
        return const SettingsScreen();
    }
  }

  void _navigateToScreen(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sibarang'),
        actions: [
          const SyncStatusIndicator(),
          const SizedBox(width: 8),
        ],
      ),
      body: _buildCurrentScreen(),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentNav,
        onTap: _onNavTap,
      ),
    );
  }
}

class HomeContent extends ConsumerWidget {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    final isOwner = user?.role == UserRole.owner;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Today's Data Card
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Data hari ini',
                      style: AppTextStyles.h4,
                    ),
                    const Icon(
                      Icons.visibility,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                if (isOwner) ...[
                  _buildMetricItem('Stok Masuk', '0', AppColors.stockIn),
                  _buildMetricItem('Stok Keluar', '0', AppColors.stockOut),
                  _buildMetricItem('Omset', CurrencyFormatter.format(0), AppColors.textPrimary),
                  _buildMetricItem('Untung', CurrencyFormatter.format(0), AppColors.textPrimary),
                ] else ...[
                  _buildMetricItem('Stok Masuk', '0', AppColors.stockIn),
                  _buildMetricItem('Stok Keluar', '0', AppColors.stockOut),
                ],
                const SizedBox(height: AppSpacing.md),
                if (isOwner)
                  AppButton(
                    label: 'Lihat Laporan',
                    icon: Icons.arrow_forward,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const StockCardScreen(),
                        ),
                      );
                    },
                    variant: AppButtonVariant.primary,
                    isFullWidth: true,
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          // Quick Actions Grid
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: AppSpacing.md,
            mainAxisSpacing: AppSpacing.md,
            children: [
              _buildQuickAction(
                context,
                'Stok Masuk',
                Icons.arrow_downward,
                AppColors.stockIn,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const StockInScreen(),
                    ),
                  );
                },
              ),
              _buildQuickAction(
                context,
                'Kasir/POS',
                Icons.point_of_sale,
                AppColors.primary,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PosScreen(),
                    ),
                  );
                },
              ),
              _buildQuickAction(
                context,
                'Audit',
                Icons.checklist,
                AppColors.warning,
                () {
                  // Navigate to audit (to be implemented)
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Fitur Audit akan segera hadir')),
                  );
                },
              ),
              if (isOwner) ...[
                _buildQuickAction(
                  context,
                  'Staff',
                  Icons.people,
                  AppColors.secondary,
                  () {
                    // Navigate to staff management (to be implemented)
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Fitur Staff Management akan segera hadir')),
                    );
                  },
                ),
                _buildQuickAction(
                  context,
                  'Pengeluaran',
                  Icons.payments,
                  AppColors.secondary,
                  () {
                    // Navigate to expenses (to be implemented)
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Fitur Pengeluaran akan segera hadir')),
                    );
                  },
                ),
                _buildQuickAction(
                  context,
                  'Kontak',
                  Icons.contacts,
                  AppColors.secondary,
                  () {
                    // Navigate to contacts (to be implemented)
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Fitur Kontak akan segera hadir')),
                    );
                  },
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.bodyMedium,
          ),
          Text(
            value,
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAction(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: AppSpacing.sm),
            Text(
              label,
              style: AppTextStyles.bodySmall.copyWith(
                color: color,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

