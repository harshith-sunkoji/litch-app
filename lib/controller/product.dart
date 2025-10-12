
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class ProductController {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  List<Product> products = [];
  DocumentSnapshot? lastDocument;
  bool isFetching = false;
  bool hasMore = true;

  void addProduct(Product product) {
    products.insert(0, product); // add to top of the list
  }

  

  // Fetch products with lazy loading
  Future<void> fetchProducts({int limit = 10}) async {
    if (!hasMore || isFetching) return;
    isFetching = true;

    Query query = firestore.collection('products')
        .orderBy('createdAt', descending: true)
        .limit(limit);

    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument!);
    }

    final snapshot = await query.get();
    if (snapshot.docs.isNotEmpty) {
      lastDocument = snapshot.docs.last;
      products.addAll(snapshot.docs.map((doc) => Product.fromMap(doc.data() as Map<String, dynamic>)));
      if (snapshot.docs.length < limit) hasMore = false;
    } else {
      hasMore = false;
    }

    isFetching = false;
  }

 
}
