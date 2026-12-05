import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import 'package:nan_resan/models/order_model.dart';
import 'package:nan_resan/services/settings_service.dart';

class OrderService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  /// Place a new order with all business rules
  Future<String?> placeOrder({
    required String userId,
    required String roomNumber,
    required int packageQuantity,
    required SettingsService settingsService,
  }) async {
    if (_isSubmitting) return 'در حال ثبت سفارش قبلی...';
    if (packageQuantity <= 0) return 'تعداد بسته باید بیشتر از صفر باشد';

    _isSubmitting = true;
    notifyListeners();

    try {
      // 1. Check ordering allowed
      if (!settingsService.isOrderingAllowedNow()) {
        return 'در حال حاضر امکان ثبت سفارش وجود ندارد';
      }

      // 2. Check inventory (transaction will also check)
      if (settingsService.availablePackages < packageQuantity) {
        return 'موجودی کافی نیست. موجودی فعلی: ${settingsService.availablePackages} بسته';
      }

      final totalPrice = packageQuantity * settingsService.packagePrice;
      final orderNumber = 'NR-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

      // 3. Transaction: reduce inventory + create order
      await _firestore.runTransaction((transaction) async {
        final settingsRef = _firestore.collection('settings').doc('current');
        final settingsSnap = await transaction.get(settingsRef);
        final currentAvailable = settingsSnap.data()?['availablePackages'] ?? 0;

        if (currentAvailable < packageQuantity) {
          throw Exception('موجودی کافی نیست');
        }

        // Reduce inventory
        transaction.update(settingsRef, {
          'availablePackages': currentAvailable - packageQuantity,
        });

        // Create order
        final orderRef = _firestore.collection('orders').doc();
        transaction.set(orderRef, {
          'orderNumber': orderNumber,
          'userId': userId,
          'roomNumber': roomNumber,
          'packageQuantity': packageQuantity,
          'totalPrice': totalPrice,
          'orderDate': FieldValue.serverTimestamp(),
          'orderStatus': 'submitted',
          'paymentStatus': 'unpaid',
        });
      });

      return null; // success
    } catch (e) {
      if (e.toString().contains('موجودی')) {
        return 'موجودی کافی نیست';
      }
      return 'خطا در ثبت سفارش: $e';
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Get orders for a specific user
  Stream<List<OrderModel>> getUserOrders(String userId) {
    return _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  /// Get all orders (admin) - sorted by room number
  Stream<List<OrderModel>> getAllOrders({String? statusFilter}) {
    Query query = _firestore.collection('orders').orderBy('roomNumber');

    if (statusFilter != null && statusFilter.isNotEmpty) {
      query = query.where('orderStatus', isEqualTo: statusFilter);
    }

    return query.snapshots().map((snapshot) {
      final orders = snapshot.docs
          .map((doc) => OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
      // Secondary sort by date if needed
      orders.sort((a, b) => b.orderDate.compareTo(a.orderDate));
      return orders;
    });
  }

  /// Update order status (admin)
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    await _firestore.collection('orders').doc(orderId).update({
      'orderStatus': newStatus,
    });
  }

  /// Mark as delivered
  Future<void> markAsDelivered(String orderId) async {
    await updateOrderStatus(orderId, 'delivered');
  }

  /// Mark payment received
  Future<void> markAsPaid(String orderId) async {
    await _firestore.collection('orders').doc(orderId).update({
      'paymentStatus': 'paid',
    });
  }

  /// Cancel order and restore inventory
  Future<String?> cancelOrder({
    required OrderModel order,
    required SettingsService settingsService,
  }) async {
    if (!order.canCancel) {
      return 'این سفارش قابل لغو نیست';
    }

    try {
      await _firestore.runTransaction((transaction) async {
        final orderRef = _firestore.collection('orders').doc(order.id);
        final settingsRef = _firestore.collection('settings').doc('current');

        final orderSnap = await transaction.get(orderRef);
        if (!orderSnap.exists) throw Exception('سفارش یافت نشد');

        final currentStatus = orderSnap.data()?['orderStatus'];
        if (currentStatus == 'cancelled' || currentStatus == 'delivered') {
          throw Exception('سفارش قابل لغو نیست');
        }

        // Cancel order
        transaction.update(orderRef, {'orderStatus': 'cancelled'});

        // Restore inventory
        final settingsSnap = await transaction.get(settingsRef);
        final currentAvailable = settingsSnap.data()?['availablePackages'] ?? 0;
        transaction.update(settingsRef, {
          'availablePackages': currentAvailable + order.packageQuantity,
        });
      });
      return null;
    } catch (e) {
      return 'خطا در لغو سفارش';
    }
  }

  /// Daily totals for admin
  Future<Map<String, dynamic>> getDailyTotals() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final snapshot = await _firestore
        .collection('orders')
        .where('orderDate', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('orderDate', isLessThan: Timestamp.fromDate(endOfDay))
        .get();

    int totalPackages = 0;
    int totalRevenue = 0;
    int unpaidCount = 0;
    int deliveredCount = 0;

    for (var doc in snapshot.docs) {
      final data = doc.data();
      if (data['orderStatus'] != 'cancelled') {
        totalPackages += (data['packageQuantity'] as int?) ?? 0;
        totalRevenue += (data['totalPrice'] as int?) ?? 0;
        if (data['paymentStatus'] == 'unpaid') unpaidCount++;
        if (data['orderStatus'] == 'delivered') deliveredCount++;
      }
    }

    return {
      'totalPackages': totalPackages,
      'totalRevenue': totalRevenue,
      'orderCount': snapshot.docs.length,
      'unpaidCount': unpaidCount,
      'deliveredCount': deliveredCount,
    };
  }
}
