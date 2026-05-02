import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/widgets.dart' as pw;

class InvoiceUtils3 {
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
          "${dir.path}/delivery_challan_${DateTime.now().millisecondsSinceEpoch}.png");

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
          build: (context) {
            return pw.Container(
              padding: const pw.EdgeInsets.all(12),
              child: pw.Column(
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
                                  fontWeight: pw.FontWeight.bold)),
                          pw.Text(data["companyPhone"] ?? ""),
                        ],
                      ),

                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text("Challan No."),
                          pw.Text("${data["receiptNo"] ?? ""}"),
                        ],
                      ),
                    ],
                  ),

                  pw.SizedBox(height: 10),

                  /// TITLE
                  pw.Center(
                    child: pw.Text("DELIVERY CHALLAN",
                        style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold)),
                  ),

                  pw.SizedBox(height: 10),

                  /// CUSTOMER + DATE
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text("Customer:"),
                          pw.Text(data["customerName"] ?? "",
                              style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold)),
                          pw.Text(data["phone"] ?? ""),
                        ],
                      ),

                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text("Date"),
                          pw.Text(data["date"] ?? ""),
                          pw.Text("Due"),
                          pw.Text(data["dueDate"] ?? ""),
                        ],
                      ),
                    ],
                  ),

                  pw.SizedBox(height: 10),

                  /// ITEMS TABLE
                  pw.Text("Items",
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),

                  pw.SizedBox(height: 5),

                  pw.Column(
                    children: (data["items"] as List).map((item) {
                      return pw.Container(
                        padding: const pw.EdgeInsets.all(6),
                        margin: const pw.EdgeInsets.only(bottom: 5),
                        decoration: pw.BoxDecoration(
                          border: pw.Border.all(color: PdfColors.grey),
                        ),
                        child: pw.Row(
                          mainAxisAlignment:
                          pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Expanded(child: pw.Text(item["itemName"])),
                            pw.Text("Qty: ${item["qty"]}"),
                            pw.Text("₹ ${item["salePrice"]}"),
                          ],
                        ),
                      );
                    }).toList(),
                  ),

                  pw.SizedBox(height: 10),

                  /// TOTAL
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text("Total Amount",
                          style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold)),
                      pw.Text("₹ ${data["totalAmount"] ?? 0}",
                          style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold)),
                    ],
                  ),

                  pw.SizedBox(height: 10),

                  /// NOTE
                  if ((data["note"] ?? "").toString().isNotEmpty)
                    pw.Text("Note: ${data["note"]}"),
                ],
              ),
            );
          },
        ),
      );

      final dir = await getApplicationDocumentsDirectory();
      final file = File("${dir.path}/delivery_challan.pdf");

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
    return Container(
      width: 400,
      padding: EdgeInsets.all(12),
      color: Colors.white,
      margin: EdgeInsets.only(top: 50),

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
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14)),
                  Text(data["companyPhone"] ?? "",
                      style: TextStyle(color: Colors.grey)),
                ],
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text("Challan No."),
                  Text("${data["receiptNo"]}"),
                ],
              ),
            ],
          ),

          SizedBox(height: 10),

          /// TITLE
          Center(
            child: Text("DELIVERY CHALLAN",
                style: TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 16)),
          ),

          SizedBox(height: 10),

          /// CUSTOMER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Customer"),
                  Text(data["customerName"] ?? "",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(data["phone"] ?? ""),
                ],
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text("Date"),
                  Text(data["date"] ?? ""),
                  Text("Due"),
                  Text(data["dueDate"] ?? ""),
                ],
              ),
            ],
          ),

          SizedBox(height: 10),

          /// ITEMS
          Text("Items", style: TextStyle(fontWeight: FontWeight.bold)),

          ...List.generate(data["items"]?.length ?? 0, (index) {
            var item = data["items"][index];

            return Container(
              margin: EdgeInsets.only(top: 5),
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text(item["itemName"])),
                  Text("Qty: ${item["qty"]}"),
                  Text("₹ ${item["salePrice"]}"),
                ],
              ),
            );
          }),

          SizedBox(height: 10),

          /// TOTAL
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Total Amount",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Text("₹ ${data["totalAmount"]}",
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),

          SizedBox(height: 10),

          /// NOTE
          if ((data["note"] ?? "").toString().isNotEmpty)
            Text("Note: ${data["note"]}"),
        ],
      ),
    );
  }
}