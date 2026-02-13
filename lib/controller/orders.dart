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

  String _filterStatus = 'All';
  final List<String> filterOptions = [
    'All',
    'placed',
    'shipped',
    'delivered',
    'cancelled',
    'return',
    'return initiated',
    'returned',
    'replacement',
    'replacement initiated',
  ];

  String get filterStatus => _filterStatus;

  void setFilterStatus(String status) {
    if (_filterStatus == status) return;
    _filterStatus = status;
    clear();
    fetchOrders();
  }

  /// 🔹 Initial fetch
  Future<void> fetchOrders() async {
    if (_loading) return;

    _loading = true;
    notifyListeners();

    try {
      Query query = _firestore.collection('orders');

      if (_filterStatus != 'All') {
        query = query.where('status', isEqualTo: _filterStatus);
      }

      final snapshot = await query
          .orderBy('createdAt', descending: true)
          .limit(5)
          .get();

      if (snapshot.docs.isNotEmpty) {
        _lastDoc = snapshot.docs.last;
      }

      _orders = snapshot.docs
          .map((doc) => OrderModel.fromMap(doc.data() as Map<String, dynamic>))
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
      Query query = _firestore.collection('orders');

      if (_filterStatus != 'All') {
        query = query.where('status', isEqualTo: _filterStatus);
      }

      final snapshot = await query
          .orderBy('createdAt', descending: true)
          .startAfterDocument(_lastDoc!)
          .limit(5)
          .get();

      if (snapshot.docs.isNotEmpty) {
        _lastDoc = snapshot.docs.last;
      }

      final newOrders = snapshot.docs
          .map((doc) => OrderModel.fromMap(doc.data() as Map<String, dynamic>))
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
    }
  }
}
