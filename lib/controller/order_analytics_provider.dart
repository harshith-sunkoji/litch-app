import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class OrderAnalyticsProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _loading = false;
  bool get loading => _loading;

  bool _hasFetched = false; // ✅ prevent auto refetch
  bool get hasFetched => _hasFetched;

  /// 🔢 Core counts
  int totalOrders = 0;
  int deliveredOrders = 0;
  int shippedOrders = 0;
  int cancelledOrders = 0;
  int returnedOrders = 0;
  double deliveredOrdersSubtotal = 0;

  /// 📦 Tracking analytics
  int ordersWithTracking = 0;
  int ordersWithoutTracking = 0;

  /// 💳 Payment analytics
  int codOrders = 0;
  int onlineOrders = 0;

  /// 📅 Date-based analytics
  int todayOrders = 0;
  int last7DaysOrders = 0;

  /// ⚠️ Admin attention
  int shippedWithoutTracking = 0;

  Future<void> fetchAnalytics({bool force = false}) async {
    if (_loading || (_hasFetched && !force)) return;

    _loading = true;
    notifyListeners();

    try {
      final ordersRef = _firestore.collection('orders');
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      final last7Days = now.subtract(const Duration(days: 7));

      // Run all queries in parallel
      final results = await Future.wait([
        ordersRef.count().get(), // 0: Total
        // Combine count and sum for delivered
        ordersRef
            .where('status', isEqualTo: 'delivered')
            .aggregate(count(), sum('subtotal'))
            .get(), // 1

        ordersRef.where('status', isEqualTo: 'shipped').count().get(), // 2
        ordersRef.where('status', isEqualTo: 'cancelled').count().get(), // 3
        ordersRef.where('status', isEqualTo: 'returned').count().get(), // 4
        ordersRef.where('trackingId', isNull: false).count().get(), // 5
        ordersRef.where('trackingId', isNull: true).count().get(), // 6
        ordersRef.where('paymentMethod', isEqualTo: 'cod').count().get(), // 7
        ordersRef
            .where('paymentMethod', isEqualTo: 'online')
            .count()
            .get(), // 8

        ordersRef
            .where('createdAt', isGreaterThanOrEqualTo: todayStart)
            .count()
            .get(), // 9
        ordersRef
            .where('createdAt', isGreaterThanOrEqualTo: last7Days)
            .count()
            .get(), // 10

        ordersRef
            .where('status', isEqualTo: 'shipped')
            .where('trackingId', isNull: true)
            .count()
            .get(), // 11
      ]);

      // Map results back to variables
      totalOrders = results[0].count ?? 0;

      // Delivered combined result
      deliveredOrders = results[1].count ?? 0;
      deliveredOrdersSubtotal = (results[1].getSum('subtotal') ?? 0).toDouble();

      shippedOrders = results[2].count ?? 0;
      cancelledOrders = results[3].count ?? 0;
      returnedOrders = results[4].count ?? 0;
      ordersWithTracking = results[5].count ?? 0;
      ordersWithoutTracking = results[6].count ?? 0;
      codOrders = results[7].count ?? 0;
      onlineOrders = results[8].count ?? 0;
      todayOrders = results[9].count ?? 0;
      last7DaysOrders = results[10].count ?? 0;
      shippedWithoutTracking = results[11].count ?? 0;

      _hasFetched = true;
    } catch (e) {
      debugPrint('Analytics error: $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<int> _count(Query query) async {
    final snapshot = await query.count().get();
    return snapshot.count ?? 0;
  }

  /// 🧹 Clear cache
  void clear() {
    totalOrders = 0;
    deliveredOrders = 0;
    shippedOrders = 0;
    cancelledOrders = 0;
    returnedOrders = 0;
    ordersWithTracking = 0;
    ordersWithoutTracking = 0;
    codOrders = 0;
    onlineOrders = 0;
    todayOrders = 0;
    last7DaysOrders = 0;
    shippedWithoutTracking = 0;
    _hasFetched = false;
    notifyListeners();
  }
}
