// models/order_model.dart
import 'package:flutter/foundation.dart';

enum OrderStatus {
  pending,
  accepted,
  delivered,
  cancelled
}

class Order {
  final int orderId;
  final int? deliveryDriverId;
  final int clientId;
  final OrderStatus status;
  final double totalPrice;
  final String address;
  final List<OrderItem> items;
  final DateTime? orderTime;

  const Order({
    required this.orderId,
    this.deliveryDriverId,
    required this.clientId,
    required this.status,
    required this.totalPrice,
    required this.address,
    required this.items,
    this.orderTime,
  });

  // Factory constructor to create Order from JSON
  factory Order.fromJson(Map<String, dynamic> json) {
    try {
      return Order(
        orderId: _parseInt(json['order_id']),
        deliveryDriverId: _parseNullableInt(json['delivery_driver_id']),
        clientId: _parseInt(json['client_id']),
        status: _parseOrderStatus(json['status']),
        totalPrice: _parseDouble(json['total_price']),
        address: _parseString(json['address']),
        items: _parseOrderItems(json['items']),
        orderTime: DateTime.now(), // You might get this from API in future
      );
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error parsing Order from JSON: $e');
        print('📦 Problematic JSON: $json');
      }
      rethrow;
    }
  }

  // Convert Order to JSON for sending to API
  Map<String, dynamic> toJson() {
    return {
      'order_id': orderId,
      'delivery_driver_id': deliveryDriverId,
      'client_id': clientId,
      'status': _orderStatusToString(status),
      'total_price': totalPrice.toStringAsFixed(2),
      'address': address,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }

  // Create a copy of the order with updated fields
  Order copyWith({
    int? orderId,
    int? deliveryDriverId,
    int? clientId,
    OrderStatus? status,
    double? totalPrice,
    String? address,
    List<OrderItem>? items,
    DateTime? orderTime,
  }) {
    return Order(
      orderId: orderId ?? this.orderId,
      deliveryDriverId: deliveryDriverId ?? this.deliveryDriverId,
      clientId: clientId ?? this.clientId,
      status: status ?? this.status,
      totalPrice: totalPrice ?? this.totalPrice,
      address: address ?? this.address,
      items: items ?? this.items,
      orderTime: orderTime ?? this.orderTime,
    );
  }

  // Helper methods for business logic
  bool get isAvailable => deliveryDriverId == null;
  bool get isAssignedToMe => deliveryDriverId != null; // You'll compare with current user ID
  bool get canBeAccepted => status == OrderStatus.pending && isAvailable;

  // Get restaurant name from first item
  String? get restaurantName {
    if (items.isEmpty) return null;
    return items.first.businessName;
  }

  // Get customer name (you might get this from API in future)
  String? get customerName => 'Customer #$clientId';

  // Get customer phone (you might get this from API in future)
  String? get customerPhone => 'Unknown';

  // Get restaurant address (you might get this from API in future)
  String? get restaurantAddress => 'Unknown';

  @override
  String toString() {
    return 'Order(orderId: $orderId, status: $status, totalPrice: $totalPrice, items: ${items.length})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Order && other.orderId == orderId;
  }

  @override
  int get hashCode => orderId.hashCode;

  // ========== PRIVATE HELPER METHODS ==========

  static int _parseInt(dynamic value) {
    if (value == null) throw ArgumentError('Value cannot be null');
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    return 0;
  }

  static int? _parseNullableInt(dynamic value) {
    if (value == null) return null;
    return _parseInt(value);
  }

  static double _parseDouble(dynamic value) {
    if (value == null) throw ArgumentError('Value cannot be null');
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static String _parseString(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }

  static OrderStatus _parseOrderStatus(dynamic value) {
    final statusString = _parseString(value).toLowerCase();
    switch (statusString) {
      case 'pending':
        return OrderStatus.pending;
      case 'accepted':
        return OrderStatus.accepted;
      case 'delivered':
        return OrderStatus.delivered;
      case 'cancelled':
        return OrderStatus.cancelled;
      default:
        if (kDebugMode) {
          print('⚠️ Unknown order status: $statusString, defaulting to pending');
        }
        return OrderStatus.pending;
    }
  }

  static String _orderStatusToString(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'pending';
      case OrderStatus.accepted:
        return 'accepted';
      case OrderStatus.delivered:
        return 'delivered';
      case OrderStatus.cancelled:
        return 'cancelled';
    }
  }

  static List<OrderItem> _parseOrderItems(dynamic value) {
    if (value == null || value is! List) return [];
    
    final items = <OrderItem>[];
    for (var itemData in value) {
      try {
        if (itemData is Map<String, dynamic>) {
          final item = OrderItem.fromJson(itemData);
          items.add(item);
        }
      } catch (e) {
        if (kDebugMode) {
          print('❌ Error parsing order item: $e');
          print('📦 Problematic item data: $itemData');
        }
      }
    }
    return items;
  }
}

class OrderItem {
  final String productName;
  final String productImage;
  final String businessName;
  final int quantity;
  final double price;

  const OrderItem({
    required this.productName,
    required this.productImage,
    required this.businessName,
    required this.quantity,
    required this.price,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    try {
      return OrderItem(
        productName: json['product_name']?.toString() ?? 'Unknown Product',
        productImage: json['product_image']?.toString() ?? '',
        businessName: json['business_name']?.toString() ?? 'Unknown Store',
        quantity: Order._parseInt(json['quantity']),
        price: Order._parseDouble(json['price']),
      );
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error parsing OrderItem from JSON: $e');
        print('📦 Problematic JSON: $json');
      }
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'product_name': productName,
      'product_image': productImage,
      'business_name': businessName,
      'quantity': quantity,
      'price': price.toStringAsFixed(2),
    };
  }

  double get total => quantity * price;

  @override
  String toString() {
    return 'OrderItem(productName: $productName, quantity: $quantity, price: $price)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OrderItem &&
        other.productName == productName &&
        other.quantity == quantity &&
        other.price == price;
  }

  @override
  int get hashCode => Object.hash(productName, quantity, price);
}