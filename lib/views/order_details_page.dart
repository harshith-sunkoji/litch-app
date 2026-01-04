import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:litch/components/overlay_snakbar.dart';
import 'package:litch/components/section_card.dart';
import 'package:litch/const.dart';
import 'package:litch/controller/orders.dart';
import 'package:litch/models/main_order_model.dart';
import 'package:litch/views/order_pdf_preview_page.dart';
import 'package:provider/provider.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';

class OrderDetailsPage extends StatefulWidget {
  final OrderModel order;
  const OrderDetailsPage({super.key, required this.order});

  @override
  State<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage> {
  late String _selectedStatus;

  final List<String> _orderStatuses = [
    'shipped',
    'delivered',
    'returned',
    'cancelled',
  ];
  final TextEditingController _trackingIdController = TextEditingController();
  @override
  void dispose() {
    _trackingIdController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.order.status.toLowerCase();
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return Colors.green;
      case 'shipped':
        return Colors.blue;
      case 'returned':
        return Colors.purple;
      case 'cancelled':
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
                        "ORDER ID: ${order.id}",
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
                                fit: BoxFit.cover,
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
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Total Amount",
                        style: TextStyle(fontSize: 14.sp, color: Colors.grey),
                      ),
                      Text(
                        "₹${order.subtotal}",
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                // SizedBox(height: 12.h),
                // SizedBox(
                //   width: double.infinity,
                //   height: 46.h,
                //   child: ElevatedButton.icon(
                //     style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
                //     icon: const Icon(Icons.picture_as_pdf, color: Colors.black),
                //     label: const Text(
                //       "PRINT ORDER PDF",
                //       style: TextStyle(color: Colors.black),
                //     ),
                //     onPressed: () {
                //       Navigator.push(
                //         context,
                //         MaterialPageRoute(
                //           builder: (_) => OrderPdfPreviewPage(order: order),
                //         ),
                //       );
                //     },
                //   ),
                // ),
                SizedBox(height: 20.h),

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
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showStatusUpdateDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, // 🔒 prevent accidental close
      builder: (context) {
        String localStatus = _selectedStatus;
        final TextEditingController localTrackingController =
            TextEditingController(text: _trackingIdController.text);
        final TextEditingController walletAmountController =
            TextEditingController();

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
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// 🔹 Title
                      Text(
                        "Update Order Status",
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),

                      SizedBox(height: 14.h),

                      /// 🔽 Status Dropdown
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
                            items: _orderStatuses.map((status) {
                              return DropdownMenuItem(
                                value: status,
                                child: Text(
                                  status.toUpperCase(),
                                  style: TextStyle(
                                    color: _statusColor(status),
                                    fontWeight: FontWeight.w600,
                                  ),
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

                      /// 🚚 Tracking ID
                      if (localStatus == 'shipped' ||
                          localStatus == 'returned') ...[
                        SizedBox(height: 14.h),
                        Text(
                          "Tracking ID",
                          style: TextStyle(color: Colors.grey, fontSize: 12.sp),
                        ),
                        SizedBox(height: 6.h),
                        TextField(
                          controller: localTrackingController,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: "Enter tracking number",
                            hintStyle: const TextStyle(color: Colors.white54),
                            filled: true,
                            fillColor: appTheme,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10.r),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),

                        if (localStatus == 'returned') ...[
                          SizedBox(height: 20.h),
                          TextField(
                            controller: walletAmountController,
                            style: const TextStyle(color: Colors.white),
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              hintText: "Enter Refund Amount",
                              hintStyle: const TextStyle(color: Colors.white54),
                              filled: true,
                              fillColor: appTheme,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10.r),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ],
                      ],

                      SizedBox(height: 20.h),

                      /// ✅ Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: Colors.white24),
                              ),
                              onPressed: () {
                                Navigator.pop(context);
                              },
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
                                        localStatus == 'returned') &&
                                    localTrackingController.text
                                        .trim()
                                        .isEmpty) {
                                  showTopOverlay(
                                    context,
                                    "Tracking ID is required",
                                  );
                                  return;
                                }

                                final updateData = {
                                  'status': localStatus,
                                  if (localStatus == 'shipped' ||
                                      localStatus == "returned")
                                    'trackingId': localTrackingController.text
                                        .trim(),
                                  if (localStatus == "returned")
                                    'refundAmount': FieldValue.arrayUnion([
                                      walletAmountController.text.trim(),
                                    ]),
                                };

                                await FirebaseFirestore.instance
                                    .collection('orders')
                                    .doc(widget.order.id)
                                    .update(updateData);
                                if (localStatus == "returned") {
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
}
