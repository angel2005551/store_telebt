// lib/models/order_model.dart
// هيكل البيانات متوافق مع:
//  - ملف assets/data/orders.json (fields: customer, qty, at)
//  - جداول Supabase: orders + order_items + order_timeline

class TimelineStep {
  final String step;
  final DateTime occurredAt;
  final int stepOrder;

  TimelineStep({
    required this.step,
    required this.occurredAt,
    required this.stepOrder,
  });

  /// من JSON المحلي: { "step": "...", "at": "..." }
  factory TimelineStep.fromJson(Map<String, dynamic> json, int index) {
    return TimelineStep(
      step: json['step'] as String,
      occurredAt: DateTime.parse(json['at'] as String),
      stepOrder: index + 1,
    );
  }

  /// من Supabase: { "step": "...", "occurred_at": "...", "step_order": n }
  factory TimelineStep.fromSupabase(Map<String, dynamic> row) {
    return TimelineStep(
      step: row['step'] as String,
      occurredAt: DateTime.parse(row['occurred_at'] as String),
      stepOrder: row['step_order'] as int,
    );
  }
}

class OrderItem {
  final String name;
  final int qty;
  final double price;

  OrderItem({required this.name, required this.qty, required this.price});

  double get subtotal => price * qty;

  /// من JSON المحلي: { "name": "...", "qty": 1, "price": 100 }
  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      name: json['name'] as String,
      qty: (json['qty'] as num).toInt(),
      price: (json['price'] as num).toDouble(),
    );
  }

  /// من Supabase: { "name": "...", "qty": 1, "price": 100 }
  factory OrderItem.fromSupabase(Map<String, dynamic> row) {
    return OrderItem(
      name: row['name'] as String,
      qty: (row['qty'] as num).toInt(),
      price: (row['price'] as num).toDouble(),
    );
  }
}

enum OrderStatus { newOrder, onTheWay, delivered, unknown }

extension OrderStatusExt on OrderStatus {
  String get labelAr {
    switch (this) {
      case OrderStatus.newOrder:
        return 'جديد';
      case OrderStatus.onTheWay:
        return 'في الطريق';
      case OrderStatus.delivered:
        return 'تم التوصيل';
      case OrderStatus.unknown:
        return 'غير معروف';
    }
  }

  static OrderStatus fromString(String? s) {
    switch (s) {
      case 'new':
        return OrderStatus.newOrder;
      case 'on_the_way':
        return OrderStatus.onTheWay;
      case 'delivered':
        return OrderStatus.delivered;
      default:
        return OrderStatus.unknown;
    }
  }
}

class Order {
  final String id;
  final String customerName;
  final String phone;
  final double total;
  final double deliveryFee;
  final String currency;
  final DateTime createdAt;
  final OrderStatus status;
  final String statusAr;
  final String address;
  final List<OrderItem> items;
  final List<TimelineStep> timeline;

  Order({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.total,
    required this.deliveryFee,
    required this.currency,
    required this.createdAt,
    required this.status,
    required this.statusAr,
    required this.address,
    required this.items,
    required this.timeline,
  });

  /// من JSON المحلي
  factory Order.fromJson(Map<String, dynamic> json) {
    final itemsList = (json['items'] as List? ?? [])
        .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
        .toList();
    final timelineList = (json['timeline'] as List? ?? [])
        .asMap()
        .entries
        .map((e) => TimelineStep.fromJson(e.value as Map<String, dynamic>, e.key))
        .toList();

    return Order(
      id: json['id'] as String,
      customerName: json['customer'] as String,
      phone: (json['phone'] as String?) ?? '',
      total: (json['total'] as num).toDouble(),
      deliveryFee: (json['delivery_fee'] as num? ?? 0).toDouble(),
      currency: (json['currency'] as String?) ?? 'YER',
      createdAt: DateTime.parse(json['created_at'] as String),
      status: OrderStatusExt.fromString(json['status'] as String?),
      statusAr: (json['status_ar'] as String?) ?? '',
      address: (json['address'] as String?) ?? '',
      items: itemsList,
      timeline: timelineList,
    );
  }

  /// من Supabase (بعد join المجدول)
  factory Order.fromSupabase({
    required Map<String, dynamic> row,
    required List<Map<String, dynamic>> items,
    required List<Map<String, dynamic>> timeline,
  }) {
    return Order(
      id: row['id'] as String,
      customerName: row['customer_name'] as String,
      phone: (row['phone'] as String?) ?? '',
      total: (row['total'] as num).toDouble(),
      deliveryFee: (row['delivery_fee'] as num? ?? 0).toDouble(),
      currency: (row['currency'] as String?) ?? 'YER',
      createdAt: DateTime.parse(row['created_at'] as String),
      status: OrderStatusExt.fromString(row['status'] as String?),
      statusAr: (row['status_ar'] as String?) ?? '',
      address: (row['address'] as String?) ?? '',
      items: items.map(OrderItem.fromSupabase).toList(),
      timeline: timeline
          .map(TimelineStep.fromSupabase)
          .toList()
        ..sort((a, b) => a.stepOrder.compareTo(b.stepOrder)),
    );
  }

  /// تحويل إلى JSON للحفظ في الكاش
  Map<String, dynamic> toJson() => {
        'id': id,
        'customer': customerName,
        'phone': phone,
        'total': total,
        'delivery_fee': deliveryFee,
        'currency': currency,
        'created_at': createdAt.toIso8601String(),
        'status': status == OrderStatus.newOrder
            ? 'new'
            : status == OrderStatus.onTheWay
                ? 'on_the_way'
                : status == OrderStatus.delivered
                    ? 'delivered'
                    : 'unknown',
        'status_ar': statusAr,
        'address': address,
        'items': items
            .map((i) => {'name': i.name, 'qty': i.qty, 'price': i.price})
            .toList(),
        'timeline': timeline
            .map((t) => {'step': t.step, 'at': t.occurredAt.toIso8601String()})
            .toList(),
      };
}
