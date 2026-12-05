import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:nan_resan/services/auth_service.dart';
import 'package:nan_resan/services/settings_service.dart';
import 'package:nan_resan/services/order_service.dart';
import 'package:nan_resan/theme/app_theme.dart';
import 'package:nan_resan/widgets/custom_button.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  int _quantity = 1;
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final settings = Provider.of<SettingsService>(context);
    final orderService = Provider.of<OrderService>(context);
    final user = auth.currentUser!;
    final numberFormat = NumberFormat('#,###', 'fa');

    final totalPrice = _quantity * settings.packagePrice;
    final maxQty = settings.availablePackages;

    return Scaffold(
      appBar: AppBar(
        title: const Text('سفارش جدید'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text(
                        'تعداد بسته',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'هر بسته = ۴ نان',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      QuantitySelector(
                        quantity: _quantity,
                        maxQuantity: maxQty > 0 ? maxQty : 1,
                        onIncrement: () {
                          if (_quantity < maxQty) {
                            setState(() => _quantity++);
                          }
                        },
                        onDecrement: () {
                          if (_quantity > 1) {
                            setState(() => _quantity--);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'حداکثر موجودی: $maxQty بسته',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Card(
                color: AppTheme.secondary,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _PriceRow(
                        label: 'تعداد نان',
                        value: '${_quantity * 4} عدد',
                      ),
                      const Divider(height: 24),
                      _PriceRow(
                        label: 'قیمت واحد',
                        value: '${numberFormat.format(settings.packagePrice)} تومان',
                      ),
                      const Divider(height: 24),
                      _PriceRow(
                        label: 'مبلغ کل',
                        value: '${numberFormat.format(totalPrice)} تومان',
                        isTotal: true,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'پرداخت هنگام تحویل انجام می‌شود.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              CustomButton(
                text: 'تأیید و ثبت سفارش',
                isLoading: _isSubmitting || orderService.isSubmitting,
                onPressed: maxQty > 0 && _quantity > 0
                    ? () => _submitOrder(context, user.id, user.roomNumber, settings, orderService)
                    : null,
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('انصراف'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitOrder(
    BuildContext context,
    String userId,
    String roomNumber,
    SettingsService settings,
    OrderService orderService,
  ) async {
    // Confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأیید سفارش'),
        content: Text(
          'آیا از ثبت $_quantity بسته (مجموع ${_quantity * 4} نان) به مبلغ ${NumberFormat('#,###', 'fa').format(_quantity * settings.packagePrice)} تومان مطمئن هستید؟\n\nپس از ثبت امکان ویرایش وجود ندارد.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('خیر'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('بله، ثبت کن'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isSubmitting = true);

    final error = await orderService.placeOrder(
      userId: userId,
      roomNumber: roomNumber,
      packageQuantity: _quantity,
      settingsService: settings,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('سفارش با موفقیت ثبت شد'),
        backgroundColor: AppTheme.success,
      ),
    );
    Navigator.pop(context);
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;

  const _PriceRow({
    required this.label,
    required this.value,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 18 : 15,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: AppTheme.textPrimary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 20 : 15,
            fontWeight: FontWeight.bold,
            color: isTotal ? AppTheme.primaryDark : AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }
}
