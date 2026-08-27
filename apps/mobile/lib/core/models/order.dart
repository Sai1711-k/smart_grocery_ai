import 'cart_item.dart';

class OrderModel {
  final String id;
  final String orderNumber;
  final String customerName;
  final String deliveryAddress;
  final String paymentMethod;
  final double totalAmount;
  final double subtotal;
  final double deliveryFee;
  final double tax;
  String status; // 'pending', 'confirmed', 'processing', 'shipped', 'delivered', 'cancelled'
  final DateTime createdAt;
  final List<CartItem> items;

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.customerName,
    required this.deliveryAddress,
    required this.paymentMethod,
    required this.totalAmount,
    required this.subtotal,
    this.deliveryFee = 40.0,
    required this.tax,
    required this.status,
    required this.createdAt,
    required this.items,
  });

  bool get isActive => status != 'delivered' && status != 'cancelled';
  bool get isDelivered => status == 'delivered';
  bool get isCancelled => status == 'cancelled';

  String get statusLabel {
    switch (status) {
      case 'pending': return 'Order Placed';
      case 'confirmed': return 'Confirmed';
      case 'processing': return 'Preparing';
      case 'shipped': return 'Out for Delivery';
      case 'delivered': return 'Delivered';
      case 'cancelled': return 'Cancelled';
      default: return status[0].toUpperCase() + status.substring(1);
    }
  }

  // Calculate seconds remaining in the 25-minute live delivery window
  int get remainingSecondsIn25MinWindow {
    if (status == 'delivered' || status == 'cancelled') return 0;
    final twentyFiveMinWindow = createdAt.add(const Duration(minutes: 25));
    final diff = twentyFiveMinWindow.difference(DateTime.now()).inSeconds;
    return diff > 0 ? diff : 0;
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id']?.toString() ?? 'ord_${DateTime.now().millisecondsSinceEpoch}',
      orderNumber: json['order_number'] ?? json['orderNumber'] ?? 'GRO-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      customerName: json['customer_name'] ?? json['customerName'] ?? 'Guest Customer',
      deliveryAddress: json['delivery_address'] ?? 'Chettipedu, Thandalam, Chennai, PIN: 602105',
      paymentMethod: json['payment_method'] ?? 'UPI / QR',
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 340.0,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 280.0,
      deliveryFee: (json['delivery_fee'] as num?)?.toDouble() ?? 40.0,
      tax: (json['tax'] as num?)?.toDouble() ?? 20.0,
      status: json['status'] ?? 'pending',
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) ?? DateTime.now() : DateTime.now(),
      items: [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_number': orderNumber,
      'customer_name': customerName,
      'delivery_address': deliveryAddress,
      'payment_method': paymentMethod,
      'total_amount': totalAmount,
      'subtotal': subtotal,
      'delivery_fee': deliveryFee,
      'tax': tax,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

// Type alias so screens can use either `Order` or `OrderModel`
typedef Order = OrderModel;
