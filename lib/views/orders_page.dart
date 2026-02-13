import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:litch/const.dart';
import 'package:litch/controller/orders.dart';
import 'package:litch/models/main_order_model.dart';
import 'package:litch/views/order_details_page.dart';
import 'package:provider/provider.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrdersProvider>().fetchOrders();
    });

    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final provider = context.read<OrdersProvider>();

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200.h) {
      provider.loadMoreOrders();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appTheme,
      body: Consumer<OrdersProvider>(
        builder: (context, provider, _) {
          return Column(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                color: black,
                child: Row(
                  children: [
                    Text(
                      "Filter by Status:",
                      style: TextStyle(color: Colors.white, fontSize: 14.sp),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        decoration: BoxDecoration(
                          color: appTheme,
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: provider.filterStatus,
                            dropdownColor: appTheme,
                            icon: const Icon(
                              Icons.arrow_drop_down,
                              color: Colors.white,
                            ),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13.sp,
                            ),
                            items: provider.filterOptions.map((status) {
                              return DropdownMenuItem(
                                value: status,
                                child: Text(status.toUpperCase()),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                provider.setFilterStatus(val);
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Builder(
                  builder: (context) {
                    if (provider.loading && provider.orders.isEmpty) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (provider.orders.isEmpty) {
                      return Center(
                        child: Text(
                          "No orders found",
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.white,
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      controller: _scrollController,
                      padding: EdgeInsets.all(12.w),
                      itemCount:
                          provider.orders.length + (provider.hasMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == provider.orders.length) {
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 24.h),
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        final order = provider.orders[index];
                        return InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => OrderDetailsPage(order: order),
                              ),
                            );
                          },
                          child: AdminOrderCard(order: order),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class AdminOrderCard extends StatelessWidget {
  final OrderModel order;
  const AdminOrderCard({super.key, required this.order});

  Color _statusColor() {
    switch (order.status.toLowerCase()) {
      case 'delivered':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      case 'shipped':
        return Colors.blue;
      case 'placed':
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final address = order.address;

    return Card(
      elevation: 1,
      color: black,
      margin: EdgeInsets.only(bottom: 10.h),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
      child: Padding(
        padding: EdgeInsets.all(12.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🔹 Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SelectableText(
                  "ORDER ID: ${order.id.substring(0, 8)}...",
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13.sp,
                    color: Colors.white,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: _statusColor().withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Text(
                    order.status.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                      color: _statusColor(),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 8.h),

            /// 🔹 Customer Info
            Text(
              "Customer: ${address.name}",
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.white,
                fontSize: 13.sp,
              ),
            ),

            SizedBox(height: 4.h),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Mobile: ${address.mobile}",
                  style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                ),
                Text(
                  "${order.createdAt.day}/${order.createdAt.month}/${order.createdAt.year}",
                  style: TextStyle(fontSize: 12.sp, color: Colors.white),
                ),
              ],
            ),

            SizedBox(height: 6.h),

            /// 🔹 Address
            Text(
              "${address.addressLine}, ${address.city}, ${address.state}",
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12.sp, color: Colors.grey),
            ),

            SizedBox(height: 10.h),
            const Divider(height: 1),
            SizedBox(height: 8.h),

            /// 🔹 Footer
            Row(
              children: [
                Text(
                  "${order.items.length} items",
                  style: TextStyle(fontSize: 12.sp, color: Colors.amber),
                ),
                const Spacer(),
                Text(
                  "₹${order.subtotal}",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15.sp,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
