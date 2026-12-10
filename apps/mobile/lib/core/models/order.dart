import 'cart_item.dart';
import 'product.dart';

class OrderModel {
  final String id;
  final String orderNumber;
  final String customerName;
  final String customerEmail;
  final String deliveryAddress;
  final String paymentMethod;
  final double totalAmount;
  final double subtotal;
  final double deliveryFee;
  final double tax;
  String status; // 'pending', 'accepted', 'packing', 'out_for_delivery', 'delivered', 'cancelled'
  final String? deliveryPartnerId;
  final String? deliveryPartnerName;
  final String? deliveryPartnerPhone;
  final double? partnerLat;
  final double? partnerLng;
  final DateTime createdAt;
  final DateTime? acceptedAt;
  final DateTime? packedAt;
  final DateTime? outForDeliveryAt;
  final DateTime? deliveredAt;
  final List<CartItem> items;

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.customerName,
    this.customerEmail = '',
    required this.deliveryAddress,
    required this.paymentMethod,
    required this.totalAmount,
    required this.subtotal,
    this.deliveryFee = 40.0,
    required this.tax,
    required this.status,
    this.deliveryPartnerId,
    this.deliveryPartnerName,
    this.deliveryPartnerPhone,
    this.partnerLat,
    this.partnerLng,
    required this.createdAt,
    this.acceptedAt,
    this.packedAt,
    this.outForDeliveryAt,
    this.deliveredAt,
    required this.items,
  });

  static String normalizeStatus(String? raw) {
    final s = (raw ?? 'pending').toLowerCase().trim();
    if (s == 'confirmed') return 'accepted';
    if (s == 'processing' || s == 'preparing' || s == 'packed') return 'packing';
    if (s == 'shipped' || s == 'on_the_way' || s == 'en_route') return 'out_for_delivery';
    if (const {'accepted', 'packing', 'out_for_delivery', 'delivered', 'cancelled'}.contains(s)) {
      return s;
    }
    return 'pending';
  }

  static const stages = ['pending', 'accepted', 'packing', 'out_for_delivery', 'delivered'];

  int get stageIndex => stages.indexOf(normalizeStatus(status));

  bool get isActive {
    final st = normalizeStatus(status);
    return st != 'delivered' && st != 'cancelled';
  }

  bool get isDelivered => normalizeStatus(status) == 'delivered';
  bool get isCancelled => normalizeStatus(status) == 'cancelled';
  bool get canCancel {
    final st = normalizeStatus(status);
    return st == 'pending' || st == 'accepted';
  }

  String get statusLabel {
    switch (normalizeStatus(status)) {
      case 'pending':
        return 'Order Placed';
      case 'accepted':
        return 'Accepted by Partner';
      case 'packing':
        return 'Packing Items';
      case 'out_for_delivery':
        return 'Out for Delivery';
      case 'delivered':
        return 'Delivered';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status.isEmpty ? 'Order Placed' : status[0].toUpperCase() + status.substring(1);
    }
  }

  int get remainingSecondsIn25MinWindow {
    if (!isActive) return 0;
    final window = createdAt.add(const Duration(minutes: 25));
    final diff = window.difference(DateTime.now()).inSeconds;
    return diff > 0 ? diff : 0;
  }

  static DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    return DateTime.tryParse(v.toString());
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] ?? json['order_items'] ?? []) as List<dynamic>;
    final parsedItems = rawItems.map((e) {
      final m = e as Map<String, dynamic>;
      final unitPrice = (m['unit_price'] ?? m['price'] ?? 0) as num;
      final name = (m['product_name'] ?? m['name'] ?? 'Grocery Item').toString();
      return CartItem(
        product: Product(
          id: (m['product_id'] ?? name).toString(),
          name: name,
          category: (m['category'] ?? 'General').toString(),
          price: unitPrice.toDouble(),
          imageUrl: (m['product_image'] ?? m['image_url'] ?? '').toString(),
        ),
        quantity: (m['quantity'] as num?)?.toInt() ?? 1,
      );
    }).toList();

    return OrderModel(
      id: json['id']?.toString() ?? 'ord_${DateTime.now().millisecondsSinceEpoch}',
      orderNumber: (json['order_number'] ?? json['orderNumber'] ?? json['id'] ?? 'ORD').toString(),
      customerName: (json['customer_name'] ?? json['customerName'] ?? 'Customer').toString(),
      customerEmail: (json['customer_email'] ?? json['customerEmail'] ?? '').toString(),
      deliveryAddress: (json['delivery_address'] ?? json['deliveryAddress'] ?? 'Delivery Address').toString(),
      paymentMethod: (json['payment_method'] ?? json['paymentMethod'] ?? 'Online Payment').toString(),
      totalAmount: (json['total_amount'] ?? json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      deliveryFee: (json['delivery_fee'] as num?)?.toDouble() ?? 40.0,
      tax: (json['tax'] as num?)?.toDouble() ?? 0.0,
      status: normalizeStatus(json['status']?.toString()),
      deliveryPartnerId: json['delivery_partner_id']?.toString(),
      deliveryPartnerName: json['delivery_partner_name']?.toString(),
      deliveryPartnerPhone: json['delivery_partner_phone']?.toString(),
      partnerLat: (json['partner_lat'] as num?)?.toDouble(),
      partnerLng: (json['partner_lng'] as num?)?.toDouble(),
      createdAt: _parseDate(json['created_at']) ?? DateTime.now(),
      acceptedAt: _parseDate(json['accepted_at']),
      packedAt: _parseDate(json['packed_at']),
      outForDeliveryAt: _parseDate(json['out_for_delivery_at']),
      deliveredAt: _parseDate(json['delivered_at']),
      items: parsedItems,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_number': orderNumber,
      'customer_name': customerName,
      'customer_email': customerEmail,
      'delivery_address': deliveryAddress,
      'payment_method': paymentMethod,
      'total_amount': totalAmount,
      'subtotal': subtotal,
      'delivery_fee': deliveryFee,
      'tax': tax,
      'status': status,
      'delivery_partner_id': deliveryPartnerId,
      'delivery_partner_name': deliveryPartnerName,
      'delivery_partner_phone': deliveryPartnerPhone,
      'partner_lat': partnerLat,
      'partner_lng': partnerLng,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

typedef Order = OrderModel;
