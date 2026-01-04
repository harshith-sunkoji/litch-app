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

  /// 🔄 Fetch analytics (aggregate queries only)
  Future<void> fetchAnalytics({bool force = false}) async {
    if (_loading) return;

    // 🚫 prevent refetch unless forced
    if (_hasFetched && !force) return;

    _loading = true;
    notifyListeners();

    try {
      final ordersRef = _firestore.collection('orders');

      totalOrders = await _count(ordersRef);
      deliveredOrders = await _count(
        ordersRef.where('status', isEqualTo: 'delivered'),
      );
      shippedOrders = await _count(
        ordersRef.where('status', isEqualTo: 'shipped'),
      );
      cancelledOrders = await _count(
        ordersRef.where('status', isEqualTo: 'cancelled'),
      );
      returnedOrders = await _count(
        ordersRef.where('status', isEqualTo: 'returned'),
      );

      ordersWithTracking = await _count(
        ordersRef.where('trackingId', isNull: false),
      );
      ordersWithoutTracking = await _count(
        ordersRef.where('trackingId', isNull: true),
      );
      deliveredOrdersSubtotal = await ordersRef
          .where("status", isEqualTo: "delivered")
          .aggregate(sum("subtotal"))
          .get()
          .then((res) => (res.getSum("subtotal") ?? 0).toDouble());
      print(deliveredOrdersSubtotal);

      codOrders = await _count(
        ordersRef.where('paymentMode', isEqualTo: 'cod'),
      );
      onlineOrders = await _count(
        ordersRef.where('paymentMode', isEqualTo: 'online'),
      );

      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      final todayEnd = todayStart.add(const Duration(days: 1));

      todayOrders = await _count(
        ordersRef
            .where('createdAt', isGreaterThanOrEqualTo: todayStart)
            .where('createdAt', isLessThan: todayEnd),
      );

      last7DaysOrders = await _count(
        ordersRef.where(
          'createdAt',
          isGreaterThanOrEqualTo: now.subtract(const Duration(days: 7)),
        ),
      );

      shippedWithoutTracking = await _count(
        ordersRef
            .where('status', isEqualTo: 'shipped')
            .where('trackingId', isNull: true),
      );

      _hasFetched = true; // ✅ mark cached
    } catch (e) {
      debugPrint('Analytics error: $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// 🔢 Aggregate count helper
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
