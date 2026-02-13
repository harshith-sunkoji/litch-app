// screens/admin_dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:litch/const.dart';
import 'package:litch/views/add_product_page.dart';
import 'package:litch/views/analytics_page.dart';
import 'package:litch/views/orders_page.dart';
import 'package:litch/views/products_page.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _currentIndex = 0;

  // Screens for bottom navigation
  final List<Widget> _screens = [
   const AnalyticsScreen(),
    const OrdersScreen(),
    const ProductsScreen(),
  ];

  // Titles for AppBar
  final List<String> _titles = ['Analytics', 'Orders', 'Products'];

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);

    return Container(
      color: white,
      child: SafeArea(
        child: Scaffold(
          backgroundColor: black,
          appBar: AppBar(
            title: Text(
              _titles[_currentIndex],
              style: TextStyle(color: Colors.white, fontSize: 22.sp),
            ),
            backgroundColor: buttonTheme,
            actions: [
              IconButton(
                icon: Icon(Icons.logout, color: Colors.white, size: 25.sp),
                onPressed: () async {
                  final shouldLogout = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      backgroundColor: appTheme,
                      title: Text(
                        'Confirm Logout',
                        style: TextStyle(fontSize: 18.sp, color: Colors.white),
                      ),
                      content: Text(
                        'Are you sure you want to logout?',
                        style: TextStyle(fontSize: 16.sp, color: Colors.white),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(context, false), // Cancel
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(context, true), // Confirm
                          child: const Text(
                            'Logout',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  );

                  if (shouldLogout == true) {
                    await authService.signOut();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "Logged out successfully",
                          style: TextStyle(fontSize: 16.sp),
                        ),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
          body: _screens[_currentIndex], // Display current screen
          floatingActionButton:
              _currentIndex ==
                  2 // Only show on Products tab
              ? FloatingActionButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddProductScreen(),
                      ),
                    );
                  },
                  backgroundColor:
                      Colors.tealAccent[700], // Vibrant color for dark theme
                  foregroundColor: Colors.black, // Icon & text color
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(Icons.add),
                )
              : null,
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentIndex,
            selectedItemColor: Colors.black,
            unselectedItemColor: Colors.white,
            backgroundColor: buttonTheme,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.analytics_outlined),
                label: 'Analytics',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.shopping_cart_outlined),
                label: 'Orders',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.inventory_2_outlined),
                label: 'Products',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
