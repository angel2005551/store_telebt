// lib/screens/orders_list_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/order_model.dart';
import '../providers/orders_provider.dart';
import '../widgets/order_card.dart';
import '../widgets/shimmer_loader.dart';
import '../widgets/offline_banner.dart';
import 'order_detail_screen.dart';

class OrdersListScreen extends StatefulWidget {
  const OrdersListScreen({super.key});

  @override
  State<OrdersListScreen> createState() => _OrdersListScreenState();
}

class _OrdersListScreenState extends State<OrdersListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrdersProvider>().loadOrders();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    await context.read<OrdersProvider>().loadOrders(forceRefresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'طلباتي',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1A1A2E),
                fontFamily: 'Cairo',
              ),
            ),
            Text(
              'وصّل — تتبّع طلباتك أولاً بأول',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w400,
                fontFamily: 'Cairo',
              ),
            ),
          ],
        ),
        actions: [
          Consumer<OrdersProvider>(
            builder: (context, provider, _) {
              final isOnline = !provider.isOffline && !provider.isStale;
              return Padding(
                padding: const EdgeInsets.only(left: 16, right: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (provider.state == LoadingState.success)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isOnline
                              ? const Color(0xFFE8F5E9)
                              : const Color(0xFFFFF3E0),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isOnline
                                  ? Icons.cloud_done_rounded
                                  : Icons.cloud_off_rounded,
                              size: 13,
                              color: isOnline
                                  ? const Color(0xFF1B5E20)
                                  : const Color(0xFFE65100),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isOnline ? 'مباشر' : 'محفوظ',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isOnline
                                    ? const Color(0xFF1B5E20)
                                    : const Color(0xFFE65100),
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(width: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        'assets/images/wasl_logo.jpg',
                        width: 38,
                        height: 38,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFEEEEEE)),
        ),
      ),
      body: Consumer<OrdersProvider>(
        builder: (context, provider, _) {
          return Column(
            children: [
              OfflineBanner(
                isOffline: provider.isOffline,
                isStale: provider.isStale,
                lastUpdated: provider.lastUpdated,
                onRetry: _onRefresh,
              ),
              if (provider.state == LoadingState.success &&
                  provider.orders.isNotEmpty)
                _buildSearchAndFilters(provider),
              Expanded(child: _buildBody(provider)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSearchAndFilters(OrdersProvider provider) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Column(
        children: [
          // شريط البحث
          TextField(
            controller: _searchController,
            onChanged: provider.setSearchQuery,
            textInputAction: TextInputAction.search,
            style: const TextStyle(fontSize: 13, fontFamily: 'Cairo'),
            decoration: InputDecoration(
              hintText: 'ابحث برقم الطلب، اسم العميل، الصنف، أو العنوان...',
              hintStyle: const TextStyle(
                fontSize: 13,
                color: Color(0xFF9CA3AF),
                fontFamily: 'Cairo',
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                size: 20,
                color: Color(0xFF9CA3AF),
              ),
              suffixIcon: provider.searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      color: const Color(0xFF6B7280),
                      onPressed: () {
                        _searchController.clear();
                        provider.setSearchQuery('');
                      },
                    )
                  : null,
              filled: true,
              fillColor: const Color(0xFFF4F6F8),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 10),
          // أزرار التصفية حسب الحالة
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChipItem(
                  icon: Icons.apps_rounded,
                  label: 'الكل (${provider.countByStatus(null)})',
                  selected: provider.statusFilter == null,
                  onTap: () => provider.setStatusFilter(null),
                ),
                const SizedBox(width: 8),
                _FilterChipItem(
                  icon: Icons.inventory_2_rounded,
                  label: 'جديد (${provider.countByStatus(OrderStatus.newOrder)})',
                  selected: provider.statusFilter == OrderStatus.newOrder,
                  onTap: () => provider.setStatusFilter(OrderStatus.newOrder),
                ),
                const SizedBox(width: 8),
                _FilterChipItem(
                  icon: Icons.local_shipping_rounded,
                  label:
                      'في الطريق (${provider.countByStatus(OrderStatus.onTheWay)})',
                  selected: provider.statusFilter == OrderStatus.onTheWay,
                  onTap: () => provider.setStatusFilter(OrderStatus.onTheWay),
                ),
                const SizedBox(width: 8),
                _FilterChipItem(
                  icon: Icons.check_circle_rounded,
                  label:
                      'تم التوصيل (${provider.countByStatus(OrderStatus.delivered)})',
                  selected: provider.statusFilter == OrderStatus.delivered,
                  onTap: () => provider.setStatusFilter(OrderStatus.delivered),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(OrdersProvider provider) {
    switch (provider.state) {
      case LoadingState.idle:
      case LoadingState.loading:
        return const ShimmerLoader();

      case LoadingState.error:
        return _buildError(provider);

      case LoadingState.success:
        final visibleOrders = provider.filteredOrders;
        return RefreshIndicator(
          onRefresh: _onRefresh,
          color: const Color(0xFF1B5E20),
          displacement: 24,
          child: visibleOrders.isEmpty
              ? _buildEmpty(provider)
              : ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(top: 10, bottom: 24),
                  itemCount: visibleOrders.length,
                  itemBuilder: (context, index) {
                    final order = visibleOrders[index];
                    return OrderCard(
                      order: order,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => OrderDetailScreen(order: order),
                          ),
                        );
                      },
                    );
                  },
                ),
        );
    }
  }

  Widget _buildError(OrdersProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFFFCE8E6),
                borderRadius: BorderRadius.circular(40),
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                size: 40,
                color: Color(0xFFD93025),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'تعذّر تحميل الطلبات',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A2E),
                fontFamily: 'Cairo',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              provider.errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF6B7280),
                height: 1.6,
                fontFamily: 'Cairo',
              ),
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: () => provider.loadOrders(),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text(
                'إعادة المحاولة',
                style:
                    TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B5E20),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty(OrdersProvider provider) {
    final hasActiveFilter =
        provider.statusFilter != null || provider.searchQuery.isNotEmpty;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 100),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              children: [
                Icon(
                  hasActiveFilter
                      ? Icons.search_off_rounded
                      : Icons.inbox_rounded,
                  size: 64,
                  color: const Color(0xFFBDBDBD),
                ),
                const SizedBox(height: 14),
                Text(
                  hasActiveFilter
                      ? 'لا توجد طلبات مطابقة للبحث أو التصفية'
                      : 'لا توجد طلبات بعد',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF6B7280),
                    fontFamily: 'Cairo',
                  ),
                ),
                if (hasActiveFilter) ...[
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () {
                      _searchController.clear();
                      provider.setSearchQuery('');
                      provider.setStatusFilter(null);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF1B5E20),
                      side: const BorderSide(color: Color(0xFF1B5E20)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'عرض كل الطلبات',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF1B5E20) : const Color(0xFFF4F6F8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? const Color(0xFF1B5E20)
                : const Color(0xFFE5E7EB),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: selected ? Colors.white : const Color(0xFF6B7280),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: selected ? Colors.white : const Color(0xFF4B5563),
                fontFamily: 'Cairo',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
