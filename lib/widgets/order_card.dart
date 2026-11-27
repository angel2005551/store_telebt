// lib/widgets/order_card.dart

import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../utils/formatters.dart';
import 'status_badge.dart';

class OrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback onTap;

  const OrderCard({super.key, required this.order, required this.onTap});

  ({IconData icon, Color color, Color bg}) _statusVisuals(OrderStatus status) {
    switch (status) {
      case OrderStatus.newOrder:
        return (
          icon: Icons.inventory_2_rounded,
          color: const Color(0xFF1A73E8),
          bg: const Color(0xFFE8F0FE),
        );
      case OrderStatus.onTheWay:
        return (
          icon: Icons.local_shipping_rounded,
          color: const Color(0xFFE65100),
          bg: const Color(0xFFFFF3E0),
        );
      case OrderStatus.delivered:
        return (
          icon: Icons.check_circle_rounded,
          color: const Color(0xFF1B5E20),
          bg: const Color(0xFFE8F5E9),
        );
      case OrderStatus.unknown:
        return (
          icon: Icons.receipt_long_rounded,
          color: const Color(0xFF5F6368),
          bg: const Color(0xFFF1F3F4),
        );
    }
  }

  IconData _iconForItem(String name) {
    final n = name.toLowerCase();
    if (n.contains('شاي') ||
        n.contains('قهوة') ||
        n.contains('عصير') ||
        n.contains('حليب') ||
        n.contains('ماء') ||
        n.contains('مشروب')) {
      return Icons.local_cafe_rounded;
    }
    if (n.contains('شاورما') ||
        n.contains('برجر') ||
        n.contains('بيتزا') ||
        n.contains('دجاج') ||
        n.contains('لحم') ||
        n.contains('وجبة') ||
        n.contains('خبز')) {
      return Icons.fastfood_rounded;
    }
    if (n.contains('رز') ||
        n.contains('زيت') ||
        n.contains('سكر') ||
        n.contains('دقيق') ||
        n.contains('طماطم') ||
        n.contains('خضار') ||
        n.contains('فاكهة') ||
        n.contains('تمر') ||
        n.contains('بقالة')) {
      return Icons.shopping_basket_rounded;
    }
    if (n.contains('هاتف') ||
        n.contains('جوال') ||
        n.contains('شاحن') ||
        n.contains('سماعة') ||
        n.contains('كابل')) {
      return Icons.devices_rounded;
    }
    if (n.contains('دواء') || n.contains('علاج') || n.contains('فيتامين')) {
      return Icons.medical_services_outlined;
    }
    return Icons.inventory_2_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final visuals = _statusVisuals(order.status);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE8ECEF)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // الصف 1: أيقونة الحالة + رقم الطلب والزبون + شارة الحالة
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: visuals.bg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          visuals.icon,
                          color: visuals.color,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  order.id,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF1A1A2E),
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    order.customerName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF4B5563),
                                      fontFamily: 'Cairo',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            // التاريخ والعنوان في سطر واحد مضغوط
                            Row(
                              children: [
                                const Icon(
                                  Icons.schedule_rounded,
                                  size: 12,
                                  color: Color(0xFF9CA3AF),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  AppFormatters.formatDateTime(order.createdAt),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF6B7280),
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                                if (order.address.isNotEmpty) ...[
                                  const Text(
                                    ' • ',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF9CA3AF),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      order.address,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF6B7280),
                                        fontFamily: 'Cairo',
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Hero(
                        tag: 'order-status-${order.id}',
                        child: Material(
                          color: Colors.transparent,
                          child: StatusBadge(
                            status: order.status,
                            labelOverride: order.statusAr.isNotEmpty
                                ? order.statusAr
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // الصف 2: شريط أفقي رفيع ومضغوط للأصناف المطلوبة
                  if (order.items.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 26,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: order.items.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 6),
                        itemBuilder: (context, index) {
                          final item = order.items[index];
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(7),
                              border:
                                  Border.all(color: const Color(0xFFE5E7EB)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _iconForItem(item.name),
                                  size: 12,
                                  color: const Color(0xFF1B5E20),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${item.name} ×${item.qty}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF374151),
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],

                  const SizedBox(height: 8),
                  const Divider(height: 1, color: Color(0xFFF3F4F6)),
                  const SizedBox(height: 7),

                  // الصف 3: عدد الأصناف + الإجمالي + سهم الدخول
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.shopping_bag_outlined,
                            size: 13,
                            color: Color(0xFF6B7280),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            AppFormatters.formatItemsCount(order.items.length),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6B7280),
                              fontFamily: 'Cairo',
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Text(
                            AppFormatters.formatAmount(
                                order.total, order.currency),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1B5E20),
                              fontFamily: 'Cairo',
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.chevron_left_rounded,
                            size: 18,
                            color: Color(0xFF9CA3AF),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
