import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/widgets.dart' as pw;

class InvoiceUtils2 {
  static ScreenshotController controller = ScreenshotController();

  /// ================= IMAGE =================
  static Future<File?> generateImage({
    required Map<String, dynamic> data,
  }) async {
    try {
      final imageBytes = await controller.captureFromWidget(
        Material(
          child: _invoiceUI(data),
        ),
      );

      final dir = await getApplicationDocumentsDirectory();
      final file = File(
          "${dir.path}/sale_return_${DateTime.now().millisecondsSinceEpoch}.png");

      await file.writeAsBytes(imageBytes);
      return file;
    } catch (e) {
      print("Image Error: $e");
      return null;
    }
  }

  /// ================= PDF =================
  static Future<File?> generatePDF({
    required Map<String, dynamic> data,
  }) async {
    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.Page(
          margin: pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          build: (context) {
            final title = data["title"] ?? "Invoice"; // 🔥 ADDED

            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [

                /// HEADER
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(data["companyName"] ?? "",
                            style: pw.TextStyle(
                                fontSize: 11,
                                fontWeight: pw.FontWeight.bold)),
                        pw.Text(data["companyPhone"] ?? "",
                            style: pw.TextStyle(fontSize: 9)),
                      ],
                    ),
                    pw.Text("Return No.\n${data["receiptNo"] ?? 1}",
                        textAlign: pw.TextAlign.right,
                        style: pw.TextStyle(fontSize: 10)),
                  ],
                ),

                pw.SizedBox(height: 6),

                /// TITLE (UPDATED)
                pw.Center(
                  child: pw.Text(title,
                      style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold)),
                ),

                pw.SizedBox(height: 8),

                /// CUSTOMER
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text("Return from"),
                        pw.Text(data["customerName"] ?? "",
                            style: pw.TextStyle(
                                fontWeight: pw.FontWeight.bold)),
                        pw.Text(data["phone"] ?? "No Phone"),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text("Return Date"),
                        pw.Text(_formatDate(data["date"])),
                        pw.Text("Inv No: ${data["invoiceNo"] ?? ""}"),
                        pw.Text("Inv Date: ${_formatDate(data["invoiceDate"])}"),
                      ],
                    ),
                  ],
                ),

                pw.SizedBox(height: 8),

                /// ITEMS
                ...(data["items"] as List? ?? []).map((item) {
                  double price = (item["salePrice"] ?? 0).toDouble();
                  double qty = (item["qty"] ?? 1).toDouble();
                  double discount = (item["discount"] ?? 0).toDouble();

                  double total = (price * qty) - discount;

                  return pw.Container(
                    margin: pw.EdgeInsets.only(bottom: 6),
                    padding: pw.EdgeInsets.all(6),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.grey300),
                      borderRadius: pw.BorderRadius.circular(4),
                    ),
                    child: pw.Column(
                      children: [
                        pw.Row(
                          mainAxisAlignment:
                          pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(item["itemName"] ?? ""),
                            pw.Text("₹ ${total.toStringAsFixed(2)}"),
                          ],
                        ),
                        pw.Row(
                          mainAxisAlignment:
                          pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text("Qty: $qty"),
                            pw.Text("₹ $price"),
                            pw.Text("Disc: ₹$discount"),
                          ],
                        ),
                      ],
                    ),
                  );
                }),

                pw.SizedBox(height: 8),

                /// TOTAL
                _pdfRow("Total", data["totalAmount"]),
                _pdfRow("Paid", data["paidAmount"]),
                _pdfRow("Balance", data["balanceDue"], isBlue: true),

                if ((data["note"] ?? "").toString().isNotEmpty)
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(top: 6),
                    child: pw.Text("Note: ${data["note"]}",
                        style: pw.TextStyle(fontSize: 9)),
                  ),
              ],
            );
          },
        ),
      );

      final dir = await getApplicationDocumentsDirectory();
      final file = File("${dir.path}/sale_return.pdf");

      await file.writeAsBytes(await pdf.save());
      return file;
    } catch (e) {
      print("PDF Error: $e");
      return null;
    }
  }

  /// ================= SHARE =================
  static Future<void> shareFile(File file) async {
    await Share.shareXFiles([XFile(file.path)]);
  }

  /// ================= UI =================
  static Widget _invoiceUI(Map<String, dynamic> data) {
    final title = data["title"] ?? "Invoice"; // 🔥 ADDED

    return Container(
      width: 380,
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 26),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          /// HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data["companyName"] ?? "",
                      style:
                      TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  Text(data["companyPhone"] ?? "",
                      style: TextStyle(fontSize: 11, color: Colors.grey)),
                ],
              ),
              Text("Return No.\n${data["receiptNo"] ?? 1}",
                  textAlign: TextAlign.right),
            ],
          ),

          SizedBox(height: 6),

          /// TITLE (UPDATED)
          Center(
            child: Text(title,
                style:
                TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          ),

          SizedBox(height: 8),

          /// CUSTOMER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Return from"),
                  Text(data["customerName"] ?? "",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(
                    (data["phone"] ?? "").toString().isNotEmpty
                        ? data["phone"]
                        : "No Phone",
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text("Return Date"),
                  Text(_formatDate(data["date"])),
                  Text("Inv No: ${data["invoiceNo"] ?? ""}"),
                ],
              )
            ],
          ),

          SizedBox(height: 8),

          /// ITEMS
          ...(data["items"] as List? ?? []).map((item) {
            double price = (item["salePrice"] ?? 0).toDouble();
            double qty = (item["qty"] ?? 1).toDouble();
            double discount = (item["discount"] ?? 0).toDouble();

            double total = (price * qty) - discount;

            return Container(
              margin: EdgeInsets.only(bottom: 6),
              padding: EdgeInsets.all(6),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                    children: [
                      Text(item["itemName"] ?? ""),
                      Text("₹ ${total.toStringAsFixed(2)}"),
                    ],
                  ),
                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Qty: $qty"),
                      Text("₹ $price"),
                      Text("Disc: ₹$discount"),
                    ],
                  ),
                ],
              ),
            );
          }),

          SizedBox(height: 8),

          _row("Total", data["totalAmount"]),
          _row("Paid", data["paidAmount"]),
          _row("Balance Due ", data["balanceDue"], isBlue: true),

          if ((data["note"] ?? "").toString().isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text("Note: ${data["note"]}"),
            ),
        ],
      ),
    );
  }

  /// ================= HELPERS =================

  static String _formatDate(dynamic d) {
    if (d == null) return "";
    try {
      return d.toString().split("T").first;
    } catch (e) {
      return "";
    }
  }

  static Widget _row(String t, dynamic v, {bool isBlue = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(t),
          Text("₹ ${v ?? 0}",
              style: TextStyle(
                  color: isBlue ? Colors.blue : Colors.black,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  static pw.Widget _pdfRow(String t, dynamic v,
      {bool isBlue = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(t),
          pw.Text("₹ ${v ?? 0}",
              style: pw.TextStyle(
                  color: isBlue ? PdfColors.blue : PdfColors.black)),
        ],
      ),
    );
  }
}