// test/widget_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orders_app/models/order_model.dart';
import 'package:orders_app/screens/order_detail_screen.dart';
import 'package:orders_app/utils/formatters.dart';
import 'package:orders_app/widgets/order_card.dart';

void main() {
  test('Order.fromJson parses Wasl JSON schema correctly', () {
    final json = {
      'id': 'W-1040',
      'customer': 'محمد الحميري',
      'phone': '+967771000000',
      'total': 36000,
      'currency': 'YER',
      'delivery_fee': 1500,
      'created_at': '2026-11-01T08:00:00+03:00',
      'status': 'new',
      'status_ar': 'جديد',
      'address': 'صنعاء، حدة',
      'items': [
        {'name': 'رز بسمتي 10 كيلو', 'qty': 1, 'price': 18000},
      ],
      'timeline': [
        {'step': 'استلمنا الطلب', 'at': '2026-11-01T08:00:00+03:00'},
      ],
    };

    final order = Order.fromJson(json);
    expect(order.id, 'W-1040');
    expect(order.customerName, 'محمد الحميري');
    expect(order.status, OrderStatus.newOrder);
    expect(order.items.length, 1);
    expect(order.items.first.qty, 1);
    expect(order.timeline.length, 1);
    expect(AppFormatters.formatAmount(order.total, order.currency), '36,000 ر.ي');
  });

  testWidgets('OrderDetailScreen renders Arabic RTL order details',
      (WidgetTester tester) async {
    final order = Order(
      id: 'W-1041',
      customerName: 'فاطمة العريقي',
      phone: '+967771004111',
      total: 19200,
      deliveryFee: 1500,
      currency: 'YER',
      createdAt: DateTime.parse('2026-11-02T09:07:00+03:00'),
      status: OrderStatus.onTheWay,
      statusAr: 'في الطريق',
      address: 'صنعاء، الأصبحي',
      items: [
        OrderItem(name: 'زيت طبخ 1.8 لتر', qty: 2, price: 4200),
      ],
      timeline: [
        TimelineStep(
          step: 'استلمنا الطلب',
          occurredAt: DateTime.parse('2026-11-02T09:07:00+03:00'),
          stepOrder: 1,
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar', 'SA'),
        supportedLocales: const [Locale('ar', 'SA')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: OrderDetailScreen(order: order),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('تفاصيل الطلب'), findsOneWidget);
    expect(find.text('حالة الطلب: في الطريق'), findsOneWidget);
    expect(find.text('الأصناف المطلوبة (1)'), findsOneWidget);
    expect(find.text('فاطمة العريقي'), findsOneWidget);
    expect(find.text('صنعاء، الأصبحي'), findsOneWidget);
    expect(find.text('زيت طبخ 1.8 لتر'), findsOneWidget);
    expect(find.text('19,200 ر.ي'), findsOneWidget);
  });

  testWidgets('OrderCard displays customer ordered items preview',
      (WidgetTester tester) async {
    final order = Order(
      id: 'W-1042',
      customerName: 'سالم باوزير',
      phone: '+967771004222',
      total: 12500,
      deliveryFee: 1000,
      currency: 'YER',
      createdAt: DateTime.parse('2026-11-03T10:15:00+03:00'),
      status: OrderStatus.newOrder,
      statusAr: 'جديد',
      address: 'عدن، المنصورة',
      items: [
        OrderItem(name: 'شاي عدني ممتاز', qty: 2, price: 3000),
        OrderItem(name: 'حليب مبخر', qty: 3, price: 1833),
      ],
      timeline: const [],
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar', 'SA'),
        supportedLocales: const [Locale('ar', 'SA')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: OrderCard(order: order, onTap: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('سالم باوزير'), findsOneWidget);
    expect(find.text('شاي عدني ممتاز ×2'), findsOneWidget);
    expect(find.text('حليب مبخر ×3'), findsOneWidget);
    expect(find.text('صنفان'), findsOneWidget);
  });
}
