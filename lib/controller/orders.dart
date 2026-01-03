import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:litch/models/main_order_model.dart';

class OrdersProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<OrderModel> _orders = [];
  bool _loading = false;
  bool _hasMore = true;

  DocumentSnapshot? _lastDoc;

  List<OrderModel> get orders => _orders;
  bool get loading => _loading;
  bool get hasMore => _hasMore;

  /// 🔹 Initial fetch
  Future<void> fetchOrders() async {
    if (_loading) return;

    _loading = true;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection('orders')
          .orderBy('createdAt', descending: true)
          .limit(5)
          .get();

      if (snapshot.docs.isNotEmpty) {
        _lastDoc = snapshot.docs.last;
      }

      _orders = snapshot.docs
          .map((doc) => OrderModel.fromMap(doc.data()))
          .toList();

      _hasMore = snapshot.docs.length == 5;
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// 🔹 Load more
  Future<void> loadMoreOrders() async {
    if (_loading || !_hasMore || _lastDoc == null) return;

    _loading = true;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection('orders')
          .orderBy('createdAt', descending: true)
          .startAfterDocument(_lastDoc!)
          .limit(5)
          .get();

      if (snapshot.docs.isNotEmpty) {
        _lastDoc = snapshot.docs.last;
      }

      final newOrders = snapshot.docs
          .map((doc) => OrderModel.fromMap(doc.data()))
          .toList();

      _orders.addAll(newOrders);

      _hasMore = snapshot.docs.length == 5;
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void clear() {
    _orders.clear();
    _lastDoc = null;
    _hasMore = true;
    notifyListeners();
  }
  void updateStatusInList(String orderId, String newStatus, String trackingId) {
    final index = _orders.indexWhere((order) => order.id == orderId);
    if (index != -1) {
      _orders[index].status = newStatus;
      _orders[index].trackingId = trackingId;
      notifyListeners();
    }}
}
