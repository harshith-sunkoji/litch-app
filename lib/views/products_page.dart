import 'package:flutter/material.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.inventory, size: 80, color: Colors.green),
          SizedBox(height: 20),
          Text('Products List', style: TextStyle(fontSize: 20)),
        ],
      ),
    );
  }
}
