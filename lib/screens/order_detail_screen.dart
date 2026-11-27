// lib/screens/order_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/order_model.dart';
import '../providers/orders_provider.dart';
import '../utils/formatters.dart';
import '../widgets/offline_banner.dart';
import '../widgets/status_badge.dart';

class OrderDetailScreen extends StatefulWidget {
  final Order order;

  const OrderDetailScreen({super.key, required this.order});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  static const List<String> _standardStages = [
    'استلمنا الطلب',
    'خرج مع المندوب',
    'تم التوصيل',
  ];

  bool _isRefreshing = false;

  OrdersProvider? _tryReadProvider(BuildContext context, {bool listen = true}) {
    try {
      return Provider.of<OrdersProvider>(context, listen: listen);
    } catch (_) {
      return null;
    }
  }

  Future<void> _onRefresh() async {
    final provider = _tryReadProvider(context, listen: false);
    if (provider == null || _isRefreshing) return;

    setState(() => _isRefreshing = true);
    final updated = await provider.refreshOrderDetail(widget.order.id);
    if (!mounted) return;
    setState(() => _isRefreshing = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          updated
              ? 'تم تحديث بيانات الطلب بنجاح'
              : 'تعذّر التحديث حالياً، يتم عرض آخر نسخة محفوظة',
          style: const TextStyle(fontFamily: 'Cairo'),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = _tryReadProvider(context, listen: true);
    final order = provider?.getOrderById(widget.order.id) ?? widget.order;
    final rows = _buildTimelineRows(order);
    final completedCount = rows.where((r) => r.done).length;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        color: const Color(0xFF1B5E20),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            _buildSliverAppBar(context, order, canRefresh: provider != null),
            if (provider != null && (provider.isOffline || provider.isStale))
              SliverToBoxAdapter(
                child: OfflineBanner(
                  isOffline: provider.isOffline,
                  isStale: provider.isStale,
                  lastUpdated: provider.lastUpdated,
                  onRetry: _onRefresh,
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildOrderStatusOverviewCard(
                      order: order,
                      completedStages: completedCount,
                      totalStages: rows.length,
                    ),
                    const SizedBox(height: 16),
                    _buildItemsList(order),
                    const SizedBox(height: 16),
                    _buildDeliveryTimeline(rows),
                    const SizedBox(height: 16),
                    _buildCustomerAndAddressCard(context, order),
                    const SizedBox(height: 16),
                    _buildSummaryCard(order),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSliverAppBar(
    BuildContext context,
    Order order, {
    required bool canRefresh,
  }) {
    return SliverAppBar(
      expandedHeight: 185,
      pinned: true,
      backgroundColor: Colors.white,
      foregroundColor: const Color(0xFF1A1A2E),
      elevation: 0,
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: Material(
          color: const Color(0xFFF4F6F8),
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => Navigator.pop(context),
            child: const Icon(Icons.arrow_back_rounded, size: 20),
          ),
        ),
      ),
      title: Text(
        order.id,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: Color(0xFF1A1A2E),
          fontFamily: 'Cairo',
        ),
      ),
      actions: [
        if (canRefresh)
          IconButton(
            tooltip: 'تحديث الطلب',
            onPressed: _isRefreshing ? null : _onRefresh,
            icon: _isRefreshing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF1B5E20),
                    ),
                  )
                : const Icon(Icons.refresh_rounded, color: Color(0xFF1B5E20)),
          ),
        IconButton(
          tooltip: 'نسخ رقم الطلب',
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: order.id));
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'تم نسخ رقم الطلب',
                    style: TextStyle(fontFamily: 'Cairo'),
                  ),
                  duration: Duration(seconds: 2),
                ),
              );
            }
          },
          icon: const Icon(Icons.copy_rounded, size: 19),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: SafeArea(
          bottom: false,
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(20, 56, 20, 14),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'تفاصيل الطلب',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1A1A2E),
                              fontFamily: 'Cairo',
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${order.id} • ${order.customerName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF1B5E20),
                              fontWeight: FontWeight.w700,
                              fontFamily: 'Cairo',
                            ),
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
                          labelOverride:
                              order.statusAr.isNotEmpty ? order.statusAr : null,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  AppFormatters.formatDateTime(order.createdAt),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                    fontFamily: 'Cairo',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, color: Color(0xFFEEEEEE)),
      ),
    );
  }

  Widget _buildOrderStatusOverviewCard({
    required Order order,
    required int completedStages,
    required int totalStages,
  }) {
    final statusLabel =
        order.statusAr.isNotEmpty ? order.statusAr : order.status.labelAr;
    final totalUnits = order.items.fold<int>(0, (sum, item) => sum + item.qty);
    final progress = totalStages > 0
        ? (completedStages / totalStages).clamp(0.0, 1.0)
        : 0.0;

    final String statusDescription;
    final Color accentColor;
    switch (order.status) {
      case OrderStatus.newOrder:
        statusDescription = 'تم استلام الطلب وهو قيد التجهيز حالياً.';
        accentColor = const Color(0xFF1A73E8);
        break;
      case OrderStatus.onTheWay:
        statusDescription = 'الطلب خرج مع المندوب وفي طريقه إلى العميل.';
        accentColor = const Color(0xFFE65100);
        break;
      case OrderStatus.delivered:
        statusDescription = 'تم تسليم الطلب للعميل بنجاح.';
        accentColor = const Color(0xFF1B5E20);
        break;
      case OrderStatus.unknown:
        statusDescription = 'جارٍ متابعة حالة الطلب.';
        accentColor = const Color(0xFF5F6368);
        break;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accentColor.withValues(alpha: 0.08),
            Colors.white,
          ],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.verified_outlined,
                  color: accentColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'حالة الطلب: $statusLabel',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1A1A2E),
                        fontFamily: 'Cairo',
                      ),
                    ),
                    Text(
                      statusDescription,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF4B5563),
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: const Color(0xFFE5E7EB),
              valueColor: AlwaysStoppedAnimation<Color>(accentColor),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'التقدم: $completedStages من $totalStages مراحل',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: accentColor,
                  fontFamily: 'Cairo',
                ),
              ),
              Text(
                '${AppFormatters.formatItemsCount(order.items.length)}${totalUnits > 0 ? ' ($totalUnits قطعة)' : ''}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF4B5563),
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<_TimelineDisplayRow> _buildTimelineRows(Order order) {
    final completedByName = <String, TimelineStep>{
      for (final step in order.timeline) step.step: step,
    };

    final rows = <_TimelineDisplayRow>[];
    for (final stageName in _standardStages) {
      final matched = completedByName[stageName];
      rows.add(_TimelineDisplayRow(
        title: stageName,
        occurredAt: matched?.occurredAt,
        done: matched != null,
      ));
    }

    // إضافة أي مراحل إضافية غير قياسية إن وُجدت
    for (final step in order.timeline) {
      if (!_standardStages.contains(step.step)) {
        rows.add(_TimelineDisplayRow(
          title: step.step,
          occurredAt: step.occurredAt,
          done: true,
        ));
      }
    }
    return rows;
  }

  Widget _buildDeliveryTimeline(List<_TimelineDisplayRow> rows) {
    return _SectionCard(
      icon: Icons.local_shipping_rounded,
      title: 'مراحل التوصيل',
      child: Column(
        children: List.generate(rows.length, (index) {
          final row = rows[index];
          final isLast = index == rows.length - 1;
          final isDone = row.done;
          final isCurrent = isDone && (isLast || !rows[index + 1].done);

          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 36,
                  child: Column(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isDone
                              ? (isCurrent
                                  ? const Color(0xFF1B5E20)
                                  : const Color(0xFF34A853))
                              : const Color(0xFFEEEEEE),
                          boxShadow: isCurrent
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF1B5E20)
                                        .withValues(alpha: 0.28),
                                    blurRadius: 8,
                                    spreadRadius: 2,
                                  )
                                ]
                              : null,
                        ),
                        child: Icon(
                          isDone ? Icons.check_rounded : Icons.circle,
                          size: isDone ? 16 : 8,
                          color:
                              isDone ? Colors.white : const Color(0xFFBDBDBD),
                        ),
                      ),
                      if (!isLast)
                        Expanded(
                          child: Container(
                            width: 2,
                            margin: const EdgeInsets.symmetric(vertical: 2),
                            color: isDone
                                ? const Color(0xFF34A853)
                                : const Color(0xFFE5E7EB),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: isLast ? 0 : 20, top: 3),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              row.title,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isCurrent
                                    ? FontWeight.w800
                                    : (isDone
                                        ? FontWeight.w600
                                        : FontWeight.w400),
                                color: isDone
                                    ? const Color(0xFF1A1A2E)
                                    : const Color(0xFF9CA3AF),
                                fontFamily: 'Cairo',
                              ),
                            ),
                            Text(
                              row.occurredAt != null
                                  ? AppFormatters.formatTime(row.occurredAt!)
                                  : 'لم يتم بعد',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDone
                                    ? const Color(0xFF6B7280)
                                    : const Color(0xFFBDBDBD),
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ],
                        ),
                        if (row.occurredAt != null)
                          Text(
                            AppFormatters.formatDate(row.occurredAt!),
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF9CA3AF),
                              fontFamily: 'Cairo',
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCustomerAndAddressCard(BuildContext context, Order order) {
    return _SectionCard(
      icon: Icons.location_on_rounded,
      title: 'بيانات العميل والعنوان',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.person_outline_rounded,
                  size: 18, color: Color(0xFF6B7280)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  order.customerName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A2E),
                    fontFamily: 'Cairo',
                  ),
                ),
              ),
            ],
          ),
          if (order.phone.isNotEmpty) ...[
            const SizedBox(height: 10),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () async {
                await Clipboard.setData(ClipboardData(text: order.phone));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'تم نسخ رقم الهاتف',
                        style: TextStyle(fontFamily: 'Cairo'),
                      ),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    const Icon(Icons.phone_outlined,
                        size: 18, color: Color(0xFF1B5E20)),
                    const SizedBox(width: 8),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        order.phone,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1B5E20),
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.copy_rounded,
                        size: 14, color: Color(0xFF9CA3AF)),
                  ],
                ),
              ),
            ),
          ],
          if (order.address.isNotEmpty) ...[
            const SizedBox(height: 10),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () async {
                await Clipboard.setData(ClipboardData(text: order.address));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'تم نسخ عنوان التوصيل',
                        style: TextStyle(fontFamily: 'Cairo'),
                      ),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              },
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.home_outlined,
                      size: 18, color: Color(0xFF6B7280)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      order.address,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF374151),
                        height: 1.5,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.copy_rounded,
                      size: 14, color: Color(0xFF9CA3AF)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildItemsList(Order order) {
    final totalUnits = order.items.fold<int>(0, (sum, item) => sum + item.qty);

    return _SectionCard(
      icon: Icons.shopping_bag_rounded,
      title: 'الأصناف المطلوبة (${order.items.length})',
      trailing: totalUnits > 0
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$totalUnits قطعة',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1B5E20),
                  fontFamily: 'Cairo',
                ),
              ),
            )
          : null,
      child: order.items.isEmpty
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: Text(
                  'لا توجد أصناف مسجلة لهذا الطلب',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF9CA3AF),
                    fontFamily: 'Cairo',
                  ),
                ),
              ),
            )
          : Column(
              children: List.generate(order.items.length, (index) {
                final item = order.items[index];
                final isLast = index == order.items.length - 1;
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5E9),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: Text(
                                '${item.qty}×',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF1B5E20),
                                  fontFamily: 'Cairo',
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1F2937),
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                                Text(
                                  'سعر الوحدة: ${AppFormatters.formatAmount(item.price, order.currency)}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF6B7280),
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            AppFormatters.formatAmount(
                                item.subtotal, order.currency),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1A1A2E),
                              fontFamily: 'Cairo',
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!isLast)
                      const Divider(height: 1, color: Color(0xFFF3F4F6)),
                  ],
                );
              }),
            ),
    );
  }

  Widget _buildSummaryCard(Order order) {
    final subtotal = order.items.fold<double>(0, (s, i) => s + i.subtotal);
    final deliveryFee = order.deliveryFee;
    final total = order.total;

    return _SectionCard(
      icon: Icons.receipt_long_rounded,
      title: 'ملخص الفاتورة',
      child: Column(
        children: [
          _summaryRow('المجموع الجزئي', subtotal, order.currency),
          const SizedBox(height: 8),
          _summaryRow('رسوم التوصيل', deliveryFee, order.currency),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(color: Color(0xFFEEEEEE)),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'الإجمالي النهائي',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1A1A2E),
                  fontFamily: 'Cairo',
                ),
              ),
              Text(
                AppFormatters.formatAmount(total, order.currency),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1B5E20),
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, double amount, String currency) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF6B7280),
            fontFamily: 'Cairo',
          ),
        ),
        Text(
          AppFormatters.formatAmount(amount, currency),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
            fontFamily: 'Cairo',
          ),
        ),
      ],
    );
  }
}

class _TimelineDisplayRow {
  final String title;
  final DateTime? occurredAt;
  final bool done;

  _TimelineDisplayRow({
    required this.title,
    required this.occurredAt,
    required this.done,
  });
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final Widget child;

  const _SectionCard({
    required this.icon,
    required this.title,
    this.trailing,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEAECEF)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: const Color(0xFF1B5E20)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A2E),
                    fontFamily: 'Cairo',
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFF1F3F5)),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}
