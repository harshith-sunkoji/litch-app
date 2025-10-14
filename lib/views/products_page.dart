import 'package:flutter/material.dart';
import 'package:litch/views/edit_product.dart' show EditProductScreen;
import 'package:provider/provider.dart';
import '../controller/product.dart';
import '../models/product_model.dart';
import '../const.dart'; // for black, buttonTheme, etc.

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductController>().fetchProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final productController = context.watch<ProductController>();
    final products = productController.products;

    return Scaffold(
      backgroundColor: Colors.grey[900], // Dark background
      body: productController.isFetching && products.isEmpty
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : RefreshIndicator(
              color: Colors.greenAccent, // Refresh indicator color
              backgroundColor: Colors.grey[900],
              onRefresh: () async {
                productController.refreshProducts();
                await productController.fetchProducts();
              },
              child: ListView.builder(
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final Product product = products[index];
                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EditProductScreen(product: product),
                        ),
                      );
                    },
                    child: Card(
                      color: Colors.grey[850], // Dark card
                      margin:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      shadowColor: Colors.black,
                      elevation: 3,
                      child: ListTile(
                        leading: product.images.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: Image.network(
                                  product.images[0],
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : const Icon(Icons.image_not_supported,
                                color: Colors.white70),
                        title: Text(
                          product.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        subtitle: Text(
                          "₹${product.mrp.toStringAsFixed(2)} • ${product.category ?? ''}",
                          style: const TextStyle(color: Colors.white70),
                        ),
                        trailing: Text(
                          product.availability ?? '',
                          style: TextStyle(
                            color: product.availability == 'In Stock'
                                ? Colors.greenAccent
                                : Colors.redAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}