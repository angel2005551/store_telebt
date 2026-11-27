// lib/providers/orders_provider.dart

import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/order_model.dart';
import '../services/orders_service.dart';

enum LoadingState { idle, loading, success, error }

/// مصدر البيانات الحالي
enum DataSource { supabase, localJson, cache }

class OrdersProvider extends ChangeNotifier {
  final OrdersService _service = OrdersService();

  List<Order> _orders = [];
  LoadingState _state = LoadingState.idle;
  String _errorMessage = '';
  bool _isOffline = false;
  bool _isStale = false;
  DataSource? _dataSource;
  DateTime? _lastUpdated;

  OrderStatus? _statusFilter;
  String _searchQuery = '';

  List<Order> get orders => _orders;
  LoadingState get state => _state;
  String get errorMessage => _errorMessage;
  bool get isOffline => _isOffline;
  bool get isStale => _isStale;
  DataSource? get dataSource => _dataSource;
  DateTime? get lastUpdated => _lastUpdated;
  OrderStatus? get statusFilter => _statusFilter;
  String get searchQuery => _searchQuery;

  List<Order> get filteredOrders {
    return _orders.where((order) {
      final matchesStatus =
          _statusFilter == null || order.status == _statusFilter;
      if (!matchesStatus) return false;

      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.trim().toLowerCase();
      return order.id.toLowerCase().contains(q) ||
          order.customerName.toLowerCase().contains(q) ||
          order.address.toLowerCase().contains(q) ||
          order.items.any((item) => item.name.toLowerCase().contains(q));
    }).toList();
  }

  Order? getOrderById(String id) {
    for (final order in _orders) {
      if (order.id == id) return order;
    }
    return null;
  }

  int countByStatus(OrderStatus? status) {
    if (status == null) return _orders.length;
    return _orders.where((o) => o.status == status).length;
  }

  void setStatusFilter(OrderStatus? status) {
    if (_statusFilter == status) return;
    _statusFilter = status;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> loadOrders({bool forceRefresh = false}) async {
    // في السحب للتحديث مع وجود بيانات، لا نخفي القائمة بشاشة التحميل
    if (_orders.isEmpty || !forceRefresh) {
      if (_orders.isEmpty) {
        _state = LoadingState.loading;
        notifyListeners();
      }
    }
    _errorMessage = '';

    bool hasInternet = true;
    try {
      final connectivity = await Connectivity().checkConnectivity();
      hasInternet = connectivity.any((r) => r != ConnectivityResult.none);
    } catch (_) {
      hasInternet = true;
    }

    if (!hasInternet) {
      await _fallbackToOffline();
      return;
    }

    // 1) محاولة الجلب من Supabase
    try {
      final orders = await _service.fetchFromSupabase();
      _orders = orders;
      _isOffline = false;
      _isStale = false;
      _dataSource = DataSource.supabase;
      _lastUpdated = DateTime.now();
      _state = LoadingState.success;
      notifyListeners();
      return;
    } catch (_) {
      // تعذّر الاتصال بـ Supabase
    }

    // 2) احتياطي: الكاش المحفوظ مسبقاً إن وُجد
    final cached = await _service.getCachedOrders();
    if (cached != null && cached.isNotEmpty) {
      _orders = cached;
      _isOffline = false;
      _isStale = true;
      _dataSource = DataSource.cache;
      _lastUpdated = await _service.getCacheTime();
      _errorMessage = 'تعذّر التحديث من الخادم. يتم عرض آخر نسخة محفوظة.';
      _state = LoadingState.success;
      notifyListeners();
      return;
    }

    // 3) احتياطي: ملف JSON المحلي
    try {
      final orders = await _service.fetchFromLocalJson();
      _orders = orders;
      _isOffline = false;
      _isStale = true;
      _dataSource = DataSource.localJson;
      _errorMessage = 'تعذّر الاتصال بالخادم. يتم عرض البيانات المحلية.';
      _lastUpdated = DateTime.now();
      _state = LoadingState.success;
    } catch (_) {
      _errorMessage = 'حدث خطأ أثناء جلب الطلبات. يرجى المحاولة مجدداً.';
      _state = LoadingState.error;
    }
    notifyListeners();
  }

  Future<void> _fallbackToOffline() async {
    // عند انقطاع الإنترنت: نعرض آخر قائمة محفوظة في الكاش أولاً
    final cached = await _service.getCachedOrders();
    _lastUpdated = await _service.getCacheTime();

    if (cached != null && cached.isNotEmpty) {
      _orders = cached;
      _isOffline = true;
      _isStale = true;
      _dataSource = DataSource.cache;
      _state = LoadingState.success;
      notifyListeners();
      return;
    }

    // إذا لم يكن هناك كاش مسبق، نجرّب ملف JSON المحلي
    try {
      final orders = await _service.fetchFromLocalJson();
      _orders = orders;
      _isOffline = true;
      _isStale = true;
      _dataSource = DataSource.localJson;
      _lastUpdated = DateTime.now();
      _state = LoadingState.success;
    } catch (_) {
      _isOffline = true;
      _isStale = false;
      _errorMessage = 'لا يوجد اتصال بالإنترنت ولا توجد بيانات محفوظة مسبقاً.';
      _state = LoadingState.error;
    }
    notifyListeners();
  }

  /// تحديث تفاصيل طلب واحد من Supabase وربط النتيجة بالقائمة والكاش
  Future<bool> refreshOrderDetail(String orderId) async {
    bool hasInternet = true;
    try {
      final connectivity = await Connectivity().checkConnectivity();
      hasInternet = connectivity.any((r) => r != ConnectivityResult.none);
    } catch (_) {
      hasInternet = true;
    }

    if (!hasInternet) {
      _isOffline = true;
      _isStale = true;
      notifyListeners();
      return false;
    }

    try {
      final updated = await _service.fetchOrderDetail(orderId);
      if (updated != null) {
        final idx = _orders.indexWhere((o) => o.id == orderId);
        if (idx != -1) {
          _orders[idx] = updated;
        } else {
          _orders.insert(0, updated);
        }
        _isOffline = false;
        _isStale = false;
        _dataSource = DataSource.supabase;
        _lastUpdated = DateTime.now();
        await _service.saveCache(_orders);
        notifyListeners();
        return true;
      }
    } catch (_) {
      _isStale = true;
      notifyListeners();
    }
    return false;
  }
}
