import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String id;
  final String orderNumber;
  final String userId;
  final String roomNumber;
  final int packageQuantity;
  final int totalPrice;
  final DateTime orderDate;
  final String orderStatus; // submitted, preparing, delivered, cancelled
  final String paymentStatus; // unpaid, paid

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.userId,
    required this.roomNumber,
    required this.packageQuantity,
    required this.totalPrice,
    required this.orderDate,
    required this.orderStatus,
    required this.paymentStatus,
  });

  factory OrderModel.fromMap(Map<String, dynamic> map, String id) {
    return OrderModel(
      id: id,
      orderNumber: map['orderNumber'] ?? '',
      userId: map['userId'] ?? '',
      roomNumber: map['roomNumber'] ?? '',
      packageQuantity: map['packageQuantity'] ?? 0,
      totalPrice: map['totalPrice'] ?? 0,
      orderDate: (map['orderDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      orderStatus: map['orderStatus'] ?? 'submitted',
      paymentStatus: map['paymentStatus'] ?? 'unpaid',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'orderNumber': orderNumber,
      'userId': userId,
      'roomNumber': roomNumber,
      'packageQuantity': packageQuantity,
      'totalPrice': totalPrice,
      'orderDate': Timestamp.fromDate(orderDate),
      'orderStatus': orderStatus,
      'paymentStatus': paymentStatus,
    };
  }

  int get totalBreads => packageQuantity * 4;

  String get statusText {
    switch (orderStatus) {
      case 'submitted':
        return 'ثبت شده';
      case 'preparing':
        return 'در حال آماده‌سازی';
      case 'delivered':
        return 'تحویل داده شده';
      case 'cancelled':
        return 'لغو شده';
      default:
        return orderStatus;
    }
  }

  String get paymentText {
    return paymentStatus == 'paid' ? 'پرداخت شده' : 'پرداخت نشده';
  }

  bool get canCancel => orderStatus == 'submitted' || orderStatus == 'preparing';
}
