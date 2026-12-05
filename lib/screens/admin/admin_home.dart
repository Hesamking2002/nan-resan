import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:nan_resan/services/auth_service.dart';
import 'package:nan_resan/services/settings_service.dart';
import 'package:nan_resan/services/order_service.dart';
import 'package:nan_resan/screens/admin/admin_orders_screen.dart';
import 'package:nan_resan/screens/admin/admin_settings_screen.dart';
import 'package:nan_resan/screens/admin/admin_users_screen.dart';
import 'package:nan_resan/screens/auth/login_screen.dart';
import 'package:nan_resan/theme/app_theme.dart';

class AdminHome extends StatefulWidget {
  const AdminHome({super.key});

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  Map<String, dynamic>? _dailyTotals;
  bool _loadingTotals = true;

  @override
  void initState() {
    super.initState();
    _loadTotals();
  }

  Future<void> _loadTotals() async {
    final orderService = Provider.of<OrderService>(context, listen: false);
    final totals = await orderService.getDailyTotals();
    if (mounted) {
      setState(() {
        _dailyTotals = totals;
        _loadingTotals = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final settings = Provider.of<SettingsService>(context);
    final numberFormat = NumberFormat('#,###', 'fa');

    return Scaffold(
      appBar: AppBar(
        title: const Text('پنل مدیریت نان‌رسان'),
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
      body: RefreshIndicator(
        onRefresh: _loadTotals,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Quick status
              Card(
                color: settings.orderingEnabled
                    ? AppTheme.success.withOpacity(0.1)
                    : AppTheme.error.withOpacity(0.1),
                child: SwitchListTile(
                  title: const Text(
                    'سفارش‌گیری',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    settings.orderingEnabled ? 'فعال است' : 'غیرفعال است',
                  ),
                  value: settings.orderingEnabled,
                  activeColor: AppTheme.success,
                  onChanged: (value) async {
                    await settings.setOrderingEnabled(value);
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Inventory
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text(
                        'موجودی فعلی',
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                      Text(
                        '${settings.availablePackages}',
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                      const Text('بسته'),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => _adjustInventory(context, settings, -1),
                              child: const Text('-۱'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _showSetInventoryDialog(context, settings),
                              child: const Text('تنظیم'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => _adjustInventory(context, settings, 1),
                              child: const Text('+۱'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Daily summary
              const Text(
                'خلاصه امروز',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (_loadingTotals)
                const Center(child: CircularProgressIndicator())
              else if (_dailyTotals != null)
                Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        title: 'بسته‌ها',
                        value: '${_dailyTotals!['totalPackages']}',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SummaryCard(
                        title: 'درآمد',
                        value: numberFormat.format(_dailyTotals!['totalRevenue']),
                        subtitle: 'تومان',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SummaryCard(
                        title: 'پرداخت نشده',
                        value: '${_dailyTotals!['unpaidCount']}',
                      ),
                    ),
                  ],
                ),

              const SizedBox(height: 24),

              // Navigation buttons
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AdminOrdersScreen()),
                  );
                },
                icon: const Icon(Icons.list_alt),
                label: const Text('مدیریت سفارش‌ها'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AdminUsersScreen()),
                  );
                },
                icon: const Icon(Icons.people),
                label: const Text('مدیریت ساکنان'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AdminSettingsScreen()),
                  );
                },
                icon: const Icon(Icons.settings),
                label: const Text('تنظیمات و برنامه زمانی'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _adjustInventory(BuildContext context, SettingsService settings, int delta) async {
    final newValue = settings.availablePackages + delta;
    if (newValue < 0) return;
    await settings.setAvailablePackages(newValue);
  }

  Future<void> _showSetInventoryDialog(BuildContext context, SettingsService settings) async {
    final controller = TextEditingController(text: settings.availablePackages.toString());
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تنظیم موجودی'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'تعداد بسته'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('انصراف'),
          ),
          ElevatedButton(
            onPressed: () {
              final value = int.tryParse(controller.text);
              if (value != null && value >= 0) {
                Navigator.pop(ctx, value);
              }
            },
            child: const Text('ذخیره'),
          ),
        ],
      ),
    );
    if (result != null) {
      await settings.setAvailablePackages(result);
    }
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;

  const _SummaryCard({
    required this.title,
    required this.value,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryDark,
              ),
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
              ),
          ],
        ),
      ),
    );
  }
}
