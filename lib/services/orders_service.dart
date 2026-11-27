// lib/services/orders_service.dart
//
// استراتيجية الجلب:
//  1. أولوية: Supabase (قاعدة البيانات الحية)
//  2. احتياطي إذا فشل الاتصال: JSON المحلي من assets/data/orders.json
//  3. كاش SharedPreferences: يُخزَّن بعد كل جلب ناجح

import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/order_model.dart';

class OrdersService {
  static const String _cacheKey = 'wasl_cached_orders_v2';
  static const String _cacheTimeKey = 'wasl_cached_time_v2';

  SupabaseClient get _sb => Supabase.instance.client;

  // ─────────────────────────────────────────────
  // جلب قائمة الطلبات من Supabase
  // ─────────────────────────────────────────────
  Future<List<Order>> fetchFromSupabase() async {
    // جلب الطلبات مرتبة بالأحدث أولاً
    final ordersRes = await _sb
        .from('orders')
        .select()
        .order('created_at', ascending: false);

    // جلب كل الأصناف والجدول الزمني دفعة واحدة
    final itemsRes = await _sb.from('order_items').select();
    final timelineRes = await _sb
        .from('order_timeline')
        .select()
        .order('step_order', ascending: true);

    // تجميع حسب order_id
    final itemsByOrder = <String, List<Map<String, dynamic>>>{};
    for (final row in (itemsRes as List)) {
      final id = row['order_id'] as String;
      itemsByOrder.putIfAbsent(id, () => []).add(row as Map<String, dynamic>);
    }

    final timelineByOrder = <String, List<Map<String, dynamic>>>{};
    for (final row in (timelineRes as List)) {
      final id = row['order_id'] as String;
      timelineByOrder.putIfAbsent(id, () => []).add(row as Map<String, dynamic>);
    }

    final orders = (ordersRes as List).map((row) {
      final id = row['id'] as String;
      return Order.fromSupabase(
        row: row as Map<String, dynamic>,
        items: itemsByOrder[id] ?? [],
        timeline: timelineByOrder[id] ?? [],
      );
    }).toList();

    // حفظ في الكاش
    await saveCache(orders);
    return orders;
  }

  // ─────────────────────────────────────────────
  // جلب طلب واحد بالتفصيل من Supabase
  // ─────────────────────────────────────────────
  Future<Order?> fetchOrderDetail(String orderId) async {
    final orderRes = await _sb
        .from('orders')
        .select()
        .eq('id', orderId)
        .single();

    final itemsRes = await _sb
        .from('order_items')
        .select()
        .eq('order_id', orderId);

    final timelineRes = await _sb
        .from('order_timeline')
        .select()
        .eq('order_id', orderId)
        .order('step_order', ascending: true);

    return Order.fromSupabase(
      row: orderRes,
      items: (itemsRes as List).cast<Map<String, dynamic>>(),
      timeline: (timelineRes as List).cast<Map<String, dynamic>>(),
    );
  }

  // ─────────────────────────────────────────────
  // الاحتياطي: قراءة من ملف JSON المحلي
  // ─────────────────────────────────────────────
  Future<List<Order>> fetchFromLocalJson() async {
    final jsonString = await rootBundle.loadString('assets/data/orders.json');
    final Map<String, dynamic> data = json.decode(jsonString);
    final List<dynamic> list = data['orders'] as List;
    final orders = list.map((e) => Order.fromJson(e as Map<String, dynamic>)).toList();

    // حفظ في الكاش أيضاً
    await saveCache(orders);
    return orders;
  }

  // ─────────────────────────────────────────────
  // الكاش المحلي (SharedPreferences)
  // ─────────────────────────────────────────────
  Future<List<Order>?> getCachedOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cacheKey);
    if (raw == null) return null;
    try {
      final List<dynamic> list = json.decode(raw) as List;
      return list.map((e) => Order.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return null;
    }
  }

  Future<DateTime?> getCacheTime() async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString(_cacheTimeKey);
    return s != null ? DateTime.tryParse(s) : null;
  }

  Future<void> saveCache(List<Order> orders) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = json.encode(orders.map((o) => o.toJson()).toList());
    await prefs.setString(_cacheKey, encoded);
    await prefs.setString(_cacheTimeKey, DateTime.now().toIso8601String());
  }
}
