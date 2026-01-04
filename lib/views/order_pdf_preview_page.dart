import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:litch/models/main_order_model.dart';

class OrderPdfPreviewPage extends StatelessWidget {
  final OrderModel order;

  const OrderPdfPreviewPage({super.key, required this.order});

  /// 🔒 Removes unsupported Unicode characters for PDF
  String _sanitize(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      // Allow ASCII + ₹ symbol
      if (rune <= 0x7F || rune == 0x20B9) {
        buffer.writeCharCode(rune);
      }
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Order PDF Preview")),
      body: PdfPreview(
        allowPrinting: true,
        allowSharing: true,
        canChangePageFormat: true,
        build: (PdfPageFormat format) async {
          final pdf = pw.Document();

          pdf.addPage(
            pw.Page(
              pageFormat: format,
              margin: const pw.EdgeInsets.all(24),
              build: (_) => _buildPdfContent(),
            ),
          );

          return pdf.save();
        },
      ),
    );
  }

  /// 🔹 PDF Layout
  pw.Widget _buildPdfContent() {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        /// 🔹 Header
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              "ORDER INVOICE",
              style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
            ),
          ],
        ),

        pw.SizedBox(height: 10),
        pw.Divider(),

        /// 🔹 Order Info
        pw.Text("Order ID: ${_sanitize(order.id)}"),
        pw.Text(
          "Date: ${order.createdAt.day}/${order.createdAt.month}/${order.createdAt.year}",
        ),

        pw.SizedBox(height: 12),

        /// 🔹 Customer Details
        pw.Text(
          "Customer Details",
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 4),
        pw.Text("Name: ${_sanitize(order.address.name)}"),
        pw.Text("Mobile: ${order.address.mobile}"),
        pw.Text(
          "Address: ${_sanitize("${order.address.addressLine}, "
          "${order.address.city}, "
          "${order.address.state} - ${order.address.pincode}")}",
        ),

        pw.SizedBox(height: 16),

        /// 🔹 Items
        pw.Text("Items", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 8),

        pw.Table.fromTextArray(
          border: pw.TableBorder.all(),
          headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          headers: const ["Item", "Size", "Qty", "Price"],
          data: order.items.map((item) {
            return [
              _sanitize(item.name),
              _sanitize(item.size),
              item.quantity.toString(),
              "INR ${item.subtotal}",
            ];
          }).toList(),
        ),

        pw.SizedBox(height: 16),
        pw.Divider(),

        /// 🔹 Total
        pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            "Total Amount: INR ${order.subtotal}",
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
        ),

        pw.SizedBox(height: 20),

        /// 🔹 Footer
        pw.Text(
          "Thank you for shopping with us!",
          style: const pw.TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}
