import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class ProductController extends ChangeNotifier {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  List<Product> products = [];
  DocumentSnapshot? lastDocument;
  bool isFetching = false;
  bool hasMore = true;

  /// Add a new product locally (after adding to Firestore elsewhere)
  void addProduct(Product product) {
    try {
      products.insert(0, product);
      notifyListeners();
    } catch (e, stack) {
      debugPrint('❌ Error adding product locally: $e');
      debugPrint(stack.toString());
    }
  }

  /// Fetch products from Firestore with lazy loading
  Future<void> fetchProducts({int limit = 10}) async {
    if (!hasMore || isFetching) return;

    isFetching = true;
    notifyListeners();

    try {
      Query query = firestore
          .collection('products')
          .orderBy('createdAt', descending: true)
          .limit(limit);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument!);
      }

      final snapshot = await query.get();

      if (snapshot.docs.isNotEmpty) {
        lastDocument = snapshot.docs.last;
        products.addAll(snapshot.docs.map((doc) =>
            Product.fromMap(doc.data() as Map<String, dynamic>)));
        if (snapshot.docs.length < limit) hasMore = false;
      } else {
        hasMore = false;
      }
    } catch (e, stack) {
      debugPrint('❌ Error fetching products: $e');
      debugPrint(stack.toString());
    } finally {
      isFetching = false;
      notifyListeners();
    }
  }
 Product? getProductById(String productId) {
    try {
      return products.firstWhere(
        (p) => p.productId == productId,
      );
    } catch (e) {
      return null;
    }
  }
  Future<void> updateProduct(Product updatedProduct) async {
    try {
      // Update in Firestore
      await firestore
          .collection('products')
          .doc(updatedProduct.productId)
          .update(updatedProduct.toMap());

      // Update locally
      final index = products.indexWhere(
        (p) => p.productId == updatedProduct.productId,
      );
      
      if (index != -1) {
        products[index] = updatedProduct;
        notifyListeners();
      }
    } catch (e, stack) {
      debugPrint('❌ Error updating product: $e');
      debugPrint(stack.toString());
      rethrow;
    }
  }
  /// Clear and refresh product list
  void refreshProducts() {
    try {
      products.clear();
      lastDocument = null;
      hasMore = true;
      notifyListeners();
    } catch (e, stack) {
      debugPrint('❌ Error refreshing products: $e');
      debugPrint(stack.toString());
    }
  }
}
