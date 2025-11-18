import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/sync_status_indicator.dart';
import '../products/product_list_screen.dart';
import '../pos/pos_screen.dart';
import '../reports/stock_card_screen.dart';
import '../settings/settings_screen.dart';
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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Today's Data Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Data hari ini',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Icon(Icons.visibility),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (isOwner) ...[
                    _buildMetricItem('Stok Masuk', '0', Colors.green),
                    _buildMetricItem('Stok Keluar', '0', Colors.red),
                    _buildMetricItem('Omset', CurrencyFormatter.format(0), Colors.black),
                    _buildMetricItem('Untung', CurrencyFormatter.format(0), Colors.black),
                  ] else ...[
                    _buildMetricItem('Stok Masuk', '0', Colors.green),
                    _buildMetricItem('Stok Keluar', '0', Colors.red),
                  ],
                  const SizedBox(height: 16),
                  if (isOwner)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          // Navigate to reports
                        },
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text('Lihat Laporan'),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Quick Actions Grid
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            children: [
              _buildQuickAction(
                context,
                'Stok Masuk',
                Icons.arrow_downward,
                Colors.green,
                () {
                  // Navigate to stock in
                },
              ),
              _buildQuickAction(
                context,
                'Kasir/POS',
                Icons.point_of_sale,
                Colors.blue,
                () {
                  // Navigate to POS
                },
              ),
              _buildQuickAction(
                context,
                'Audit',
                Icons.checklist,
                Colors.orange,
                () {
                  // Navigate to audit
                },
              ),
              if (isOwner) ...[
                _buildQuickAction(
                  context,
                  'Staff',
                  Icons.people,
                  Colors.purple,
                  () {
                    // Navigate to staff management
                  },
                ),
                _buildQuickAction(
                  context,
                  'Pengeluaran',
                  Icons.payments,
                  Colors.purple,
                  () {
                    // Navigate to expenses
                  },
                ),
                _buildQuickAction(
                  context,
                  'Kontak',
                  Icons.contacts,
                  Colors.purple,
                  () {
                    // Navigate to contacts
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
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: TextStyle(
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
      borderRadius: BorderRadius.circular(8),
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

