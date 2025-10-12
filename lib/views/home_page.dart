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
  final List<String> _titles = [
    'Analytics',
    'Orders',
    'Products',
  ];

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    return Container(
      color: Colors.white,
      child: SafeArea(
        child: Scaffold(
          backgroundColor: black,
          appBar: AppBar(
            title: Text(_titles[_currentIndex],style: TextStyle(color: Colors.white,fontSize: 22.sp),),
            backgroundColor: buttonTheme,
            actions: [
              IconButton(
                icon:  Icon(Icons.logout,color: Colors.white,size: 25.sp,),
                onPressed: () async {
                  await authService.signOut();
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Logged out successfully",style: TextStyle(fontSize: 16.sp),)));
                },
              ),
            ],
          ),
          body: Column(
            children: [
             InkWell(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context)=>AddProductScreen()));
              },
               child: Container(
                margin: EdgeInsets.symmetric(horizontal: 10.w,vertical: 5.h),
                       height: 50.h,
                       width: double.infinity,
                       decoration: BoxDecoration(
                color: Colors.blueGrey.shade800,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: const Offset(0, 3),
                  ),
                ],
                       ),
                       child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_circle_outline, color: Colors.white, size: 24),
                  SizedBox(width: 8.w),
                  Text(
                    "Add New Product",
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
                       ),
                     ),
             ),
            ],
          ),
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


