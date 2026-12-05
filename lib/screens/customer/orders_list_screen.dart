import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:nan_resan/services/auth_service.dart';
import 'package:nan_resan/services/order_service.dart';
import 'package:nan_resan/services/settings_service.dart';
import 'package:nan_resan/models/order_model.dart';
import 'package:nan_resan/theme/app_theme.dart';

class OrdersListScreen extends StatelessWidget {
  const OrdersListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final orderService = Provider.of<OrderService>(context);
    final settings = Provider.of<SettingsService>(context);
    final numberFormat = NumberFormat('#,###', 'fa');
    final dateFormat = DateFormat('yyyy/MM/dd HH:mm', 'fa');

    return Scaffold(
      appBar: AppBar(
        title: const Text('سفارش‌های من'),
      ),
      body: StreamBuilder<List<OrderModel>>(
        stream: orderService.getUserOrders(auth.currentUser!.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('خطا: ${snapshot.error}'));
          }

          final orders = snapshot.data ?? [];

          if (orders.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long, size: 64, color: AppTheme.textSecondary),
                  SizedBox(height: 16),
                  Text(
                    'هنوز سفارشی ثبت نکرده‌اید',
                    style: TextStyle(fontSize: 18, color: AppTheme.textSecondary),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            order.orderNumber,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          _StatusChip(status: order.orderStatus),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        dateFormat.format(order.orderDate),
                        style: const TextStyle(color: AppTheme.textSecondary),
                      ),
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${order.packageQuantity} بسته (${order.totalBreads} نان)'),
                          Text(
                            '${numberFormat.format(order.totalPrice)} تومان',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            order.paymentText,
                            style: TextStyle(
                              color: order.paymentStatus == 'paid'
                                  ? AppTheme.success
                                  : AppTheme.warning,
                            ),
                          ),
                          if (order.canCancel)
                            TextButton(
                              onPressed: () => _cancelOrder(context, order, orderService, settings),
                              child: const Text(
                                'لغو سفارش',
                                style: TextStyle(color: AppTheme.error),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _cancelOrder(
    BuildContext context,
    OrderModel order,
    OrderService orderService,
    SettingsService settings,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('لغو سفارش'),
        content: const Text('آیا مطمئن هستید که می‌خواهید این سفارش را لغو کنید؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('خیر'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: const Text('بله، لغو کن'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final error = await orderService.cancelOrder(
      order: order,
      settingsService: settings,
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error ?? 'سفارش لغو شد'),
          backgroundColor: error != null ? AppTheme.error : AppTheme.success,
        ),
      );
    }
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String text;
    switch (status) {
      case 'submitted':
        color = AppTheme.warning;
        text = 'ثبت شده';
        break;
      case 'preparing':
        color = Colors.blue;
        text = 'آماده‌سازی';
        break;
      case 'delivered':
        color = AppTheme.success;
        text = 'تحویل شده';
        break;
      case 'cancelled':
        color = AppTheme.error;
        text = 'لغو شده';
        break;
      default:
        color = Colors.grey;
        text = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
