import 'package:flutter/material.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.shopping_cart, size: 80, color: Colors.orange),
          SizedBox(height: 20),
          Text('Orders List', style: TextStyle(fontSize: 20)),
        ],
      ),
    );
  }
}