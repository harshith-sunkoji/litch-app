import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:litch/const.dart';
import 'package:litch/controller/order_analytics_provider.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final provider = context.read<OrderAnalyticsProvider>();
      if (!provider.hasFetched) {
        provider.fetchAnalytics();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final analytics = context.watch<OrderAnalyticsProvider>();

    return Scaffold(
      backgroundColor: black,
      body: analytics.loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => analytics.fetchAnalytics(force: true),
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _revenueCard(analytics),
                    SizedBox(height: 20.h),
                    _summaryGrid(analytics),
                    SizedBox(height: 24.h),
                    _section("Order Status"),
                    _statusRow(analytics),
                    SizedBox(height: 24.h),
                    _section("Tracking"),
                    _infoCard(
                      "Orders without tracking",
                      analytics.ordersWithoutTracking,
                      Icons.warning_amber_rounded,
                      Colors.orange,
                    ),
                    SizedBox(height: 24.h),
                    _section("Payment Mode"),
                    _dualInfoRow(
                      left: _infoMini("COD", analytics.codOrders, Icons.money),
                      right: _infoMini(
                        "Online",
                        analytics.onlineOrders,
                        Icons.credit_card,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    _section("Date Based"),
                    _dualInfoRow(
                      left: _infoMini(
                        "Today",
                        analytics.todayOrders,
                        Icons.today,
                      ),
                      right: _infoMini(
                        "Last 7 Days",
                        analytics.last7DaysOrders,
                        Icons.calendar_month,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    _section("Attention Required"),
                    _alertCard(
                      "Shipped without tracking",
                      analytics.shippedWithoutTracking,
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  // ================= UI COMPONENTS =================

  Widget _revenueCard(OrderAnalyticsProvider a) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1DB954), Color(0xFF0E7C43)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(14.w),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.currency_rupee, color: Colors.white, size: 30.sp),
          ),
          SizedBox(width: 16.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Delivered Revenue",
                style: TextStyle(color: Colors.white70, fontSize: 13.sp),
              ),
              SizedBox(height: 6.h),
              Text(
                "₹ ${a.deliveredOrdersSubtotal.toStringAsFixed(2)}",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryGrid(OrderAnalyticsProvider a) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 600;
        return GridView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isWide ? 4 : 2,
            crossAxisSpacing: 12.w,
            mainAxisSpacing: 12.h,
            childAspectRatio: 1.3,
          ),
          children: [
            _summaryCard("Total", a.totalOrders, Icons.shopping_bag),
            _summaryCard("Delivered", a.deliveredOrders, Icons.check_circle),
            _summaryCard("Shipped", a.shippedOrders, Icons.local_shipping),
            _summaryCard("Cancelled", a.cancelledOrders, Icons.cancel),
          ],
        );
      },
    );
  }

  Widget _summaryCard(String t, int v, IconData i) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: appTheme,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(i, color: buttonTheme, size: 28.sp),
          const Spacer(),
          Text(
            '$v',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            t,
            style: TextStyle(color: Colors.grey, fontSize: 12.sp),
          ),
        ],
      ),
    );
  }

  Widget _section(String title) => Padding(
    padding: EdgeInsets.only(bottom: 12.h),
    child: Text(
      title,
      style: TextStyle(
        color: Colors.white,
        fontSize: 17.sp,
        fontWeight: FontWeight.bold,
      ),
    ),
  );

  Widget _statusRow(OrderAnalyticsProvider a) {
    return Column(
      children: [
        _statusTile("Delivered", a.deliveredOrders, Colors.green),
        _statusTile("Shipped", a.shippedOrders, Colors.blue),
        _statusTile("Cancelled", a.cancelledOrders, Colors.red),
        _statusTile("Returned", a.returnedOrders, Colors.orange),
      ],
    );
  }

  Widget _statusTile(String t, int c, Color col) {
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: appTheme,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: col, radius: 10),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              t,
              style: TextStyle(color: Colors.white, fontSize: 14.sp),
            ),
          ),
          Text(
            '$c',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(String t, int c, IconData i, Color color) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: appTheme,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Icon(i, color: color),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(t, style: TextStyle(color: Colors.white)),
          ),
          Text(
            '$c',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _dualInfoRow({required Widget left, required Widget right}) {
    return Row(
      children: [
        Expanded(child: left),
        SizedBox(width: 12.w),
        Expanded(child: right),
      ],
    );
  }

  Widget _infoMini(String t, int c, IconData i) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: appTheme,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(i, color: buttonTheme),
          SizedBox(height: 10.h),
          Text(
            '$c',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            t,
            style: TextStyle(color: Colors.grey, fontSize: 12.sp),
          ),
        ],
      ),
    );
  }

  Widget _alertCard(String t, int c) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: c > 0 ? Colors.red.withOpacity(0.15) : appTheme,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Icon(Icons.warning, color: c > 0 ? Colors.red : Colors.grey),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(t, style: TextStyle(color: Colors.white)),
          ),
          Text(
            '$c',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
