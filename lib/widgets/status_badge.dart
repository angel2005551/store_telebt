// lib/widgets/status_badge.dart

import 'package:flutter/material.dart';
import '../models/order_model.dart';

class StatusBadge extends StatelessWidget {
  final OrderStatus status;
  final String? labelOverride; // يقبل statusAr مباشرة من السيرفر

  const StatusBadge({super.key, required this.status, this.labelOverride});

  Color get _bgColor {
    switch (status) {
      case OrderStatus.delivered:
        return const Color(0xFFE6F4EA);
      case OrderStatus.onTheWay:
        return const Color(0xFFE8F0FE);
      case OrderStatus.newOrder:
        return const Color(0xFFFFF8E1);
      case OrderStatus.unknown:
        return Colors.grey.shade100;
    }
  }

  Color get _textColor {
    switch (status) {
      case OrderStatus.delivered:
        return const Color(0xFF1E7E34);
      case OrderStatus.onTheWay:
        return const Color(0xFF1A73E8);
      case OrderStatus.newOrder:
        return const Color(0xFFE65100);
      case OrderStatus.unknown:
        return Colors.grey.shade700;
    }
  }

  IconData get _icon {
    switch (status) {
      case OrderStatus.delivered:
        return Icons.check_circle_rounded;
      case OrderStatus.onTheWay:
        return Icons.local_shipping_rounded;
      case OrderStatus.newOrder:
        return Icons.fiber_new_rounded;
      case OrderStatus.unknown:
        return Icons.help_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = labelOverride ?? status.labelAr;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: 13, color: _textColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: _textColor,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }
}
