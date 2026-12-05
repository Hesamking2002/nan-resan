import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:nan_resan/services/order_service.dart';
import 'package:nan_resan/models/order_model.dart';
import 'package:nan_resan/theme/app_theme.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  String? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final orderService = Provider.of<OrderService>(context);
    final numberFormat = NumberFormat('#,###', 'fa');
    final dateFormat = DateFormat('MM/dd HH:mm', 'fa');

    return Scaffold(
      appBar: AppBar(
        title: const Text('مدیریت سفارش‌ها'),
        actions: [
          PopupMenuButton<String?>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) => setState(() => _statusFilter = value),
            itemBuilder: (context) => [
              const PopupMenuItem(value: null, child: Text('همه')),
              const PopupMenuItem(value: 'submitted', child: Text('ثبت شده')),
              const PopupMenuItem(value: 'preparing', child: Text('آماده‌سازی')),
              const PopupMenuItem(value: 'delivered', child: Text('تحویل شده')),
              const PopupMenuItem(value: 'cancelled', child: Text('لغو شده')),
            ],
          ),
        ],
      ),
      body: StreamBuilder<List<OrderModel>>(
        stream: orderService.getAllOrders(statusFilter: _statusFilter),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('خطا: ${snapshot.error}'));
          }

          final orders = snapshot.data ?? [];

          // Sort by room number
          orders.sort((a, b) {
            final roomA = int.tryParse(a.roomNumber) ?? 0;
            final roomB = int.tryParse(b.roomNumber) ?? 0;
            return roomA.compareTo(roomB);
          });

          if (orders.isEmpty) {
            return const Center(
              child: Text('سفارشی یافت نشد',
                  style: TextStyle(fontSize: 18, color: AppTheme.textSecondary)),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ExpansionTile(
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.primary,
                    child: Text(
                      order.roomNumber,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  title: Text(
                    'واحد ${order.roomNumber} • ${order.packageQuantity} بسته',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${dateFormat.format(order.orderDate)} • ${numberFormat.format(order.totalPrice)} ت',
                  ),
                  trailing: _StatusBadge(status: order.orderStatus),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('شماره: ${order.orderNumber}'),
                              Text(
                                order.paymentText,
                                style: TextStyle(
                                  color: order.paymentStatus == 'paid'
                                      ? AppTheme.success
                                      : AppTheme.warning,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // Actions
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (order.orderStatus == 'submitted')
                                _ActionChip(
                                  label: 'آماده‌سازی',
                                  color: Colors.blue,
                                  onTap: () => orderService.updateOrderStatus(
                                      order.id, 'preparing'),
                                ),
                              if (order.orderStatus == 'submitted' ||
                                  order.orderStatus == 'preparing')
                                _ActionChip(
                                  label: 'تحویل شد',
                                  color: AppTheme.success,
                                  onTap: () => orderService.markAsDelivered(order.id),
                                ),
                              if (order.paymentStatus == 'unpaid' &&
                                  order.orderStatus != 'cancelled')
                                _ActionChip(
                                  label: 'پرداخت شد',
                                  color: AppTheme.primaryDark,
                                  onTap: () => orderService.markAsPaid(order.id),
                                ),
                              if (order.canCancel)
                                _ActionChip(
                                  label: 'لغو',
                                  color: AppTheme.error,
                                  onTap: () async {
                                    // Note: for simplicity, admin cancel does not auto-restore here
                                    // You can enhance with SettingsService if needed
                                    await orderService.updateOrderStatus(
                                        order.id, 'cancelled');
                                  },
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case 'submitted':
        color = AppTheme.warning;
        break;
      case 'preparing':
        color = Colors.blue;
        break;
      case 'delivered':
        color = AppTheme.success;
        break;
      case 'cancelled':
        color = AppTheme.error;
        break;
      default:
        color = Colors.grey;
    }
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _ActionChip extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionChip({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label, style: TextStyle(color: color, fontSize: 13)),
      backgroundColor: color.withOpacity(0.15),
      side: BorderSide(color: color),
      onPressed: onTap,
    );
  }
}
