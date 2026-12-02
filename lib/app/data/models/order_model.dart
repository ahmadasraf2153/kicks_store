import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class OrderItemModel {
  final String productId;
  final String name;
  final String imageUrl;
  final int size;
  final int quantity;
  final int price;

  const OrderItemModel({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.size,
    required this.quantity,
    required this.price,
  });

  int get totalPrice => price * quantity;

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'name': name,
      'imageUrl': imageUrl,
      'size': size,
      'quantity': quantity,
      'price': price,
      'totalPrice': totalPrice,
    };
  }

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      productId: (map['productId'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      imageUrl: (map['imageUrl'] ?? '').toString(),
      size: (map['size'] as num?)?.toInt() ?? 0,
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
      price: (map['price'] as num?)?.toInt() ?? 0,
    );
  }
}

class OrderModel {
  final String id;
  final String userId;
  final String userEmail;
  final String recipientName;
  final String recipientPhone;
  final String shippingAddress;
  final String courier;
  final String paymentMethod;
  final List<OrderItemModel> items;
  final int subtotal;
  final int tax;
  final int shippingFee;
  final int discount;
  final int grandTotal;
  final String status;
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.userEmail,
    required this.recipientName,
    required this.recipientPhone,
    required this.shippingAddress,
    required this.courier,
    required this.paymentMethod,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.shippingFee,
    required this.discount,
    required this.grandTotal,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userEmail': userEmail,
      'recipientName': recipientName,
      'recipientPhone': recipientPhone,
      'shippingAddress': shippingAddress,
      'courier': courier,
      'paymentMethod': paymentMethod,
      'items': items.map((item) => item.toMap()).toList(),
      'subtotal': subtotal,
      'tax': tax,
      'shippingFee': shippingFee,
      'discount': discount,
      'grandTotal': grandTotal,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory OrderModel.fromMap(String id, Map<String, dynamic> map) {
    final rawDate = map['createdAt'];
    DateTime parsedDate;

    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate();
    } else if (rawDate is DateTime) {
      parsedDate = rawDate;
    } else {
      parsedDate = DateTime.now();
    }

    final rawItems = map['items'] as List? ?? [];

    return OrderModel(
      id: id,
      userId: (map['userId'] ?? '').toString(),
      userEmail: (map['userEmail'] ?? '').toString(),
      recipientName: (map['recipientName'] ?? '').toString(),
      recipientPhone: (map['recipientPhone'] ?? '').toString(),
      shippingAddress: (map['shippingAddress'] ?? '').toString(),
      courier: (map['courier'] ?? '').toString(),
      paymentMethod: (map['paymentMethod'] ?? 'COD').toString(),
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(OrderItemModel.fromMap)
          .toList(),
      subtotal: (map['subtotal'] as num?)?.toInt() ?? 0,
      tax: (map['tax'] as num?)?.toInt() ?? 0,
      shippingFee: (map['shippingFee'] as num?)?.toInt() ?? 0,
      discount: (map['discount'] as num?)?.toInt() ?? 0,
      grandTotal: (map['grandTotal'] as num?)?.toInt() ?? 0,
      status: (map['status'] ?? 'Menunggu Konfirmasi').toString(),
      createdAt: parsedDate,
    );
  }

  String get formattedGrandTotal {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    ).format(grandTotal);
  }

  String get formattedDate {
    return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(createdAt);
  }
}
