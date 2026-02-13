import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:litch/components/overlay_snakbar.dart';
import 'package:litch/components/section_card.dart';
import 'package:litch/const.dart';
import 'package:litch/controller/orders.dart';
import 'package:litch/models/main_order_model.dart';
import 'package:provider/provider.dart';

import '../services/send_email_service.dart';

class OrderDetailsPage extends StatefulWidget {
  final OrderModel order;
  const OrderDetailsPage({super.key, required this.order});

  @override
  State<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage> {
  late String _selectedStatus;

  final List<String> orderStatuses = [
    'placed',
    'shipped',
    'delivered',
    'cancel',
    'cancelled',
    'return',
    'return initiated',
    'returned',
    'replacement',
    'replacement initiated',
  ];

  final TextEditingController _trackingIdController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.order.status.toLowerCase();
  }

  @override
  void dispose() {
    _trackingIdController.dispose();
    super.dispose();
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'placed':
        return Colors.indigo;
      case 'delivered':
        return Colors.green;
      case 'shipped':
        return Colors.blue;
      case 'returned':
        return Colors.purple;
      case 'return initiated':
        return Colors.orange;
      case 'cancelled':
      case 'cancel':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final address = order.address;

    return Container(
      color: white,
      child: SafeArea(
        child: Scaffold(
          backgroundColor: appTheme,
          appBar: AppBar(
            backgroundColor: buttonTheme,
            title: const Text("Order Details"),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(14.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// 🔹 Order Header
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: black,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SelectableText(
                        "ORDER ID: ${order.id.substring(0, 15)}...",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: _statusColor(
                            _selectedStatus,
                          ).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Text(
                          _selectedStatus.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.bold,
                            color: _statusColor(_selectedStatus),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 12.h),

                /// 🔹 Customer Details
                SectionCard(
                  title: "Customer Details",
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _infoRow("Name", address.name),
                      _infoRow("Mobile", address.mobile.toString()),
                      _infoRow(
                        "Date",
                        "${order.createdAt.day}/${order.createdAt.month}/${order.createdAt.year}",
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 12.h),

                /// 🔹 Address
                SectionCard(
                  title: "Delivery Address",
                  child: Text(
                    "${address.addressLine}, ${address.city}, ${address.state} - ${address.pincode}",
                    style: TextStyle(fontSize: 13.sp, color: Colors.grey),
                  ),
                ),

                SizedBox(height: 12.h),

                /// 🔹 Items
                SectionCard(
                  title: "Items (${order.items.length})",
                  child: Column(
                    children: order.items.map((item) {
                      return Container(
                        margin: EdgeInsets.only(bottom: 10.h),
                        padding: EdgeInsets.all(10.w),
                        decoration: BoxDecoration(
                          color: appTheme,
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8.r),
                              child: Image.network(
                                item.image,
                                height: 60.h,
                                width: 60.w,
                                fit: BoxFit.contain,
                              ),
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    "Size: ${item.size} • Qty: ${item.quantity}",
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12.sp,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              "₹${item.subtotal}",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13.sp,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),

                SizedBox(height: 12.h),

                /// 🔹 Order Summary
                SectionCard(
                  title: "Order Summary",
                  child: Column(
                    children: [
                      _summaryRow(
                        "Payment Method",
                        "${order.paymentMethod[0].toUpperCase()}${order.paymentMethod.substring(1)}",
                        order.paymentMethod != "cod"
                            ? Colors.green
                            : Colors.red,
                      ),
                      _summaryRow(
                        "Total Amount",
                        "₹${order.subtotal}",
                        Colors.white,
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20.h),

                /// 🔹 Coupons
                if (widget.order.coupons.isNotEmpty) ...[
                  SectionCard(
                    title: "Applied Coupons",
                    child: Column(
                      children: widget.order.coupons.entries.map((entry) {
                        return Container(
                          margin: EdgeInsets.only(bottom: 8.h),
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 8.h,
                          ),
                          decoration: BoxDecoration(
                            color: appTheme,
                            borderRadius: BorderRadius.circular(8.r),
                            border: Border.all(color: Colors.white10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry.key,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13.sp,
                                    ),
                                  ),
                                  Text(
                                    "₹${entry.value}",
                                    style: TextStyle(
                                      color: Colors.green,
                                      fontSize: 12.sp,
                                    ),
                                  ),
                                ],
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                  size: 20,
                                ),
                                onPressed: () async {
                                  try {
                                    // Delete from Firestore
                                    await FirebaseFirestore.instance
                                        .collection('users')
                                        .doc(widget.order.userId)
                                        .update({
                                          'coupons.${entry.key}':
                                              FieldValue.delete(),
                                        });

                                    await FirebaseFirestore.instance
                                        .collection('orders')
                                        .doc(widget.order.id)
                                        .update({
                                          'coupons.${entry.key}':
                                              FieldValue.delete(),
                                        });

                                    // Update local state
                                    widget.order.coupons.remove(entry.key);
                                    // Update parent widget state as well
                                    setState(() {});

                                    showTopOverlay(
                                      context,
                                      "Coupon deleted successfully",
                                    );
                                  } catch (e) {
                                    showTopOverlay(
                                      context,
                                      "Failed to delete coupon: $e",
                                    );
                                  }
                                },
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  SizedBox(height: 20.h),
                ],

                /// 🔹 Admin Action
                SizedBox(
                  width: double.infinity,
                  height: 46.h,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: buttonTheme,
                    ),
                    onPressed: () => _showStatusUpdateDialog(context),
                    child: Text(
                      "UPDATE ORDER STATUS",
                      style: TextStyle(fontSize: 14.sp, color: black),
                    ),
                  ),
                ),

                SizedBox(height: 12.h),

                SizedBox(
                  width: double.infinity,
                  height: 46.h,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: buttonTheme,
                    ),
                    onPressed: () => _showGiveCouponDialog(context),
                    child: Text(
                      "Give Coupon",
                      style: TextStyle(fontSize: 14.sp, color: black),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showGiveCouponDialog(BuildContext context) {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
              title: Text(
                "Give Coupon",
                style: TextStyle(color: Colors.white, fontSize: 16.sp),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Coupon Name",
                      hintStyle: TextStyle(color: Colors.grey),
                      filled: true,
                      fillColor: appTheme,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.r),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Amount",
                      hintStyle: TextStyle(color: Colors.grey),
                      filled: true,
                      fillColor: appTheme,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.r),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "Cancel",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: buttonTheme),
                  onPressed: () async {
                    final name = nameController.text.trim();
                    final amount = int.tryParse(amountController.text.trim());

                    if (name.isEmpty || amount == null) {
                      showTopOverlay(context, "Please enter valid details");
                      return;
                    }

                    try {
                      final couponCode = name.toUpperCase();

                      await FirebaseFirestore.instance
                          .collection('users')
                          .doc(widget.order.userId)
                          .update({'coupons.$couponCode': amount});

                      await FirebaseFirestore.instance
                          .collection('orders')
                          .doc(widget.order.id)
                          .update({'coupons.$couponCode': amount});

                      // Update local state
                      setDialogState(() {
                        widget.order.coupons[couponCode] = amount;
                      });
                      setState(() {});

                      nameController.clear();
                      amountController.clear();
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Coupon sent successfully!")),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Failed to send coupon: $e")),
                      );
                    }
                  },
                  child: Text("Submit", style: TextStyle(color: black)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// ================= DIALOG =================

  void _showStatusUpdateDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        String localStatus = _selectedStatus;
        final localTrackingController = TextEditingController(
          text: _trackingIdController.text,
        );
        final walletAmountController = TextEditingController(text: "0");

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
              contentPadding: EdgeInsets.zero,
              content: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Update Order Status",
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),

                      SizedBox(height: 14.h),

                      /// Status dropdown
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: localStatus,
                            isExpanded: true,
                            dropdownColor: black,
                            icon: const Icon(
                              Icons.arrow_drop_down,
                              color: Colors.white,
                            ),
                            items: orderStatuses.map((status) {
                              return DropdownMenuItem(
                                value: status,
                                child: Text(
                                  status.toUpperCase(),
                                  style: const TextStyle(color: Colors.white),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val == null) return;
                              setDialogState(() {
                                localStatus = val;
                                if (localStatus != 'shipped') {
                                  localTrackingController.clear();
                                }
                              });
                            },
                          ),
                        ),
                      ),

                      /// Tracking ID
                      if (localStatus == 'shipped' ||
                          localStatus == 'returned' ||
                          localStatus == 'return initiated') ...[
                        SizedBox(height: 14.h),
                        if (localStatus != "returned")
                          Text(
                            "Tracking ID",
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 12.sp,
                            ),
                          ),
                        if (localStatus != "returned")
                          TextField(
                            controller: localTrackingController,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: "Enter tracking number",
                              filled: true,
                              fillColor: appTheme,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10.r),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                      ],

                      /// 💰 Refund Amount (FIXED)
                      if (localStatus == 'returned' ||
                          localStatus == 'cancelled') ...[
                        SizedBox(height: 20.h),
                        TextField(
                          controller: walletAmountController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: "Enter Refund Amount",
                            filled: true,
                            fillColor: appTheme,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.r),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ],

                      SizedBox(height: 20.h),

                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text(
                                "CANCEL",
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: buttonTheme,
                              ),
                              onPressed: () async {
                                if ((localStatus == 'shipped' ||
                                        localStatus == 'return initiated') &&
                                    localTrackingController.text
                                        .trim()
                                        .isEmpty) {
                                  showTopOverlay(
                                    context,
                                    "Tracking ID is required",
                                  );
                                  return;
                                }

                                await FirebaseFirestore.instance
                                    .collection('orders')
                                    .doc(widget.order.id)
                                    .update({
                                      'status': localStatus,
                                      if (localStatus == 'shipped' ||
                                          localStatus == 'return initiated')
                                        'trackingId': localTrackingController
                                            .text
                                            .trim(),
                                    });

                                if (localStatus == 'returned' ||
                                    localStatus == 'cancelled') {
                                  await FirebaseFirestore.instance
                                      .collection('users')
                                      .doc(widget.order.userId)
                                      .update({
                                        'walletAmount': FieldValue.increment(
                                          int.parse(
                                            walletAmountController.text.trim(),
                                          ),
                                        ),
                                      });
                                }

                                Provider.of<OrdersProvider>(
                                  context,
                                  listen: false,
                                ).updateStatusInList(
                                  widget.order.id,
                                  localStatus,
                                  localTrackingController.text.trim(),
                                );

                                setState(() {
                                  _selectedStatus = localStatus;
                                  _trackingIdController.text =
                                      localTrackingController.text;
                                });
                                await sendOrderUpdateEmail(
                                  widget.order,
                                  localStatus,
                                  _trackingIdController.text,
                                  walletAmountController.text,
                                  widget.order.email,
                                );

                                Navigator.pop(context);
                              },
                              child: Text(
                                "SAVE",
                                style: TextStyle(color: black, fontSize: 14.sp),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Row(
        children: [
          SizedBox(
            width: 90.w,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey, fontSize: 12.sp),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: Colors.white, fontSize: 13.sp),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, Color valueColor) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey, fontSize: 14.sp),
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
