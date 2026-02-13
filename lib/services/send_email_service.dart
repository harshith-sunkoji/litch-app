
  import 'package:flutter/material.dart';
import 'package:litch/models/main_order_model.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> sendOrderUpdateEmail(
    OrderModel order,
    String status,
    String? trackingId,
    String? refundAmount,
    String email,
  ) async {
    try {
      if (email.isEmpty) return;

      final String subject =
          "Order Update: #${order.id.substring(0, 18)} (${status.toUpperCase()})";

      final StringBuffer body = StringBuffer();

      body.writeln("Dear ${order.address.name},");
      body.writeln("");
      body.writeln(
        "We would like to inform you that the status of your order has been updated.",
      );
      body.writeln("");
      body.writeln("Order Details");
      body.writeln("----------------------------");
      body.writeln("Order ID   : #${order.id.substring(0, 18)}");
      body.writeln("Status     : ${status.toUpperCase()}");
      body.writeln(
        "Order Date : ${order.createdAt.day}/${order.createdAt.month}/${order.createdAt.year}",
      );
      body.writeln("");

      if (status.toLowerCase() == 'shipped' &&
          trackingId != null &&
          trackingId.isNotEmpty) {
        body.writeln("Shipping Information");
        body.writeln("----------------------------");
        body.writeln("Tracking ID : $trackingId");
        body.writeln("You can use this tracking ID to follow your shipment.");
        body.writeln("");
      }

      if (status.toLowerCase() == 'returned' &&
          refundAmount != null &&
          refundAmount.isNotEmpty) {
        body.writeln("Refund Information");
        body.writeln("----------------------------");
        body.writeln("Refund Amount : ₹$refundAmount");
        body.writeln(
          "The refund has been successfully credited to your wallet.",
        );
        body.writeln("");
      }

      body.writeln("Need Help?");
      body.writeln("----------------------------");
      body.writeln(
        "If you have any questions or concerns, feel free to contact our support team.",
      );
      body.writeln("");
      body.writeln("Thank you for shopping with us.");
      body.writeln("We look forward to serving you again!");
      body.writeln("");
      body.writeln("Best regards,");
      body.writeln("Litch Support Team");

      final Uri emailUri = Uri(
        scheme: 'mailto',
        path: email,
        query: _encodeQueryParameters({
          'subject': subject,
          'body': body.toString(),
        }),
      );

      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
      }
    } catch (e) {
      debugPrint("Email launch error: $e");
    }
  }

  String? _encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map(
          (MapEntry<String, String> e) =>
              '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}',
        )
        .join('&');
  }
