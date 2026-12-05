import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nan_resan/services/auth_service.dart';
import 'package:nan_resan/services/settings_service.dart';
import 'package:nan_resan/screens/customer/order_screen.dart';
import 'package:nan_resan/screens/customer/orders_list_screen.dart';
import 'package:nan_resan/screens/auth/login_screen.dart';
import 'package:nan_resan/theme/app_theme.dart';
import 'package:intl/intl.dart';

class CustomerHome extends StatelessWidget {
  const CustomerHome({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final settings = Provider.of<SettingsService>(context);
    final user = auth.currentUser!;

    final numberFormat = NumberFormat('#,###', 'fa');

    return Scaffold(
      appBar: AppBar(
        title: const Text('نان‌رسان'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await auth.logout();
              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // User info card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppTheme.primary,
                        child: Text(
                          user.name.isNotEmpty ? user.name[0] : '?',
                          style: const TextStyle(
                            fontSize: 24,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'واحد ${user.roomNumber}',
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Status cards
              Row(
                children: [
                  Expanded(
                    child: _StatusCard(
                      title: 'موجودی',
                      value: '${settings.availablePackages}',
                      subtitle: 'بسته',
                      icon: Icons.inventory_2,
                      color: settings.availablePackages > 0
                          ? AppTheme.success
                          : AppTheme.error,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatusCard(
                      title: 'وضعیت',
                      value: settings.isOrderingAllowedNow() ? 'باز' : 'بسته',
                      subtitle: settings.orderingEnabled ? 'سفارش' : 'غیرفعال',
                      icon: settings.isOrderingAllowedNow()
                          ? Icons.check_circle
                          : Icons.cancel,
                      color: settings.isOrderingAllowedNow()
                          ? AppTheme.success
                          : AppTheme.error,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text(
                        'قیمت هر بسته',
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${numberFormat.format(settings.packagePrice)} تومان',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '(هر بسته ۴ نان)',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Schedule
              if (settings.schedules.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  'برنامه سفارش',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ...settings.schedules.map((s) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.schedule, color: AppTheme.primaryDark),
                        title: Text(s.day),
                        subtitle: Text('${s.startTime} تا ${s.endTime}'),
                      ),
                    )),
              ],

              const Spacer(),

              // Main actions
              ElevatedButton.icon(
                onPressed: settings.isOrderingAllowedNow()
                    ? () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const OrderScreen()),
                        );
                      }
                    : null,
                icon: const Icon(Icons.add_shopping_cart, size: 28),
                label: const Text('سفارش جدید'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 64),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const OrdersListScreen()),
                  );
                },
                icon: const Icon(Icons.receipt_long),
                label: const Text('سفارش‌های من'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _StatusCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
