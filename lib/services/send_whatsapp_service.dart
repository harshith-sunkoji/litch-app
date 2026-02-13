import 'package:flutter/material.dart';
import 'package:litch/models/main_order_model.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> sendOrderUpdateWhatsApp(
  OrderModel order,
  String status,
  String? trackingId,
  String? refundAmount,
) async {
  try {
    final String mobile = order.address.mobile.toString();
    if (mobile.isEmpty) return;

    final StringBuffer message = StringBuffer();

    message.writeln("*Order Update: #${order.id.substring(0, 8)}...*");
    message.writeln("Status: *${status.toUpperCase()}*");
    message.writeln("");
    message.writeln("Dear ${order.address.name},");
    message.writeln("Your order status has been updated.");
    message.writeln("");
    message.writeln("*Order Details*");
    message.writeln("----------------------------");
    message.writeln(
      "Date: ${order.createdAt.day}/${order.createdAt.month}/${order.createdAt.year}",
    );

    if (status.toLowerCase() == 'shipped' &&
        trackingId != null &&
        trackingId.isNotEmpty) {
      message.writeln("");
      message.writeln("*Shipping Information*");
      message.writeln("Tracking ID: $trackingId");
      message.writeln("You can use this tracking ID to follow your shipment.");
    }

    if (status.toLowerCase() == 'returned' &&
        refundAmount != null &&
        refundAmount.isNotEmpty) {
      message.writeln("");
      message.writeln("*Refund Information*");
      message.writeln("Refund Amount: ₹$refundAmount");
      message.writeln("The refund has been credited to your wallet.");
    }

    message.writeln("");
    message.writeln("Need Help? Contact our support.");
    message.writeln("Thank you for shopping with Litch!");

    // Construct the WhatsApp URL
    // Adding country code 91 if length is 10, assuming Indian context based on currency symbol '₹' and common patterns.
    // If it's already longer, leave it.
    String formattedMobile = mobile;
    if (mobile.length == 10) {
      formattedMobile = "91$mobile";
    }

    final Uri whatsappUri = Uri.parse(
      "https://wa.me/$formattedMobile?text=${Uri.encodeComponent(message.toString())}",
    );

    if (await canLaunchUrl(whatsappUri)) {
      await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
    } else {
      debugPrint("Could not launch WhatsApp for $whatsappUri");
    }
  } catch (e) {
    debugPrint("WhatsApp launch error: $e");
  }
}
