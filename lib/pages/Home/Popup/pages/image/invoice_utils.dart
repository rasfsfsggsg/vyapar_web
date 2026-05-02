import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/widgets.dart' as pw;

class InvoiceUtils {
  static ScreenshotController controller = ScreenshotController();

  /// =========================
  /// 🖼️ IMAGE GENERATE
  /// =========================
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
          "${dir.path}/payment_in_${DateTime.now().millisecondsSinceEpoch}.png");

      await file.writeAsBytes(imageBytes);
      return file;
    } catch (e) {
      print("Image Error: $e");
      return null;
    }
  }

  /// =========================
  /// 📄 PDF GENERATE (SAME DESIGN)
  /// =========================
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

                  /// 🔥 HEADER
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [

                      /// LEFT
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(data["companyName"] ?? "",
                              style: pw.TextStyle(
                                  fontSize: 12,
                                  fontWeight: pw.FontWeight.bold)),
                          pw.Text(data["companyPhone"] ?? "",
                              style: pw.TextStyle(fontSize: 10)),
                        ],
                      ),

                      /// RIGHT
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text("Receipt No."),
                          pw.Text("${data["receiptNo"] ?? ""}"),
                        ],
                      ),
                    ],
                  ),

                  pw.SizedBox(height: 8),

                  /// TITLE
                  pw.Center(
                    child: pw.Text("Payment-In",
                        style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold)),
                  ),

                  pw.SizedBox(height: 10),

                  /// CUSTOMER + DATE
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [

                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text("Received from:"),
                          pw.Text(data["customerName"] ?? "",
                              style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold)),
                          pw.Text(data["phone"] ?? ""),
                        ],
                      ),

                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text("Date:"),
                          pw.Text(
                              data["date"] != null
                                  ? data["date"]
                                  .toString()
                                  .split(" ")
                                  .first
                                  : ""),
                        ],
                      ),
                    ],
                  ),

                  pw.SizedBox(height: 12),

                  /// AMOUNT BOX
                  pw.Container(
                    padding: const pw.EdgeInsets.all(10),
                    decoration: pw.BoxDecoration(
                      color: const PdfColor(0.9, 0.9, 0.9),
                      borderRadius: pw.BorderRadius.circular(6),
                    ),
                    child: pw.Column(
                      children: [

                        pw.Align(
                          alignment: pw.Alignment.centerLeft,
                          child: pw.Text("Amounts",
                              style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold)),
                        ),

                        pw.SizedBox(height: 6),

                        pw.Row(
                          mainAxisAlignment:
                          pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text("Received Amount"),
                            pw.Text("₹ ${data["paidAmount"] ?? 0}"),
                          ],
                        ),

                        pw.Row(
                          mainAxisAlignment:
                          pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text("Total Amount"),
                            pw.Text("₹ ${data["totalAmount"] ?? 0}",
                                style: pw.TextStyle(
                                    color: PdfColor.fromHex("#2196F3"))),
                          ],
                        ),
                      ],
                    ),
                  ),

                  pw.SizedBox(height: 10),

                  /// NOTE
                  if ((data["note"] ?? "").toString().isNotEmpty)
                    pw.Text(
                        "Transaction Description: ${data["note"]}"),
                ],
              ),
            );
          },
        ),
      );

      final dir = await getApplicationDocumentsDirectory();
      final file = File("${dir.path}/payment_in.pdf");

      await file.writeAsBytes(await pdf.save());
      return file;
    } catch (e) {
      print("PDF Error: $e");
      return null;
    }
  }

  /// =========================
  /// 📤 SHARE
  /// =========================
  static Future<void> shareFile(File file) async {
    await Share.shareXFiles([XFile(file.path)]);
  }

  /// =========================
  /// 🎨 IMAGE UI (EXACT MATCH)
  /// =========================
  static Widget _invoiceUI(Map<String, dynamic> data) {
    return Container(
      width: 400,
      padding: EdgeInsets.all(12),
      color: Colors.white,
      margin: EdgeInsets.only(top: 50), // 👈 TOP SPACE

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          /// HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data["companyName"] ?? "",
                      style:
                      TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  Text(data["companyPhone"] ?? "",
                      style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text("Receipt No."),
                  Text("${data["receiptNo"] ?? ""}"),
                ],
              ),
            ],
          ),

          SizedBox(height: 10),

          /// TITLE
          Center(
            child: Text("Payment-In",
                style:
                TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),

          SizedBox(height: 10),

          /// CUSTOMER + DATE
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Received from:"),
                  Text(data["customerName"] ?? "",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(data["phone"] ?? ""),
                ],
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text("Date:"),
                  Text(data["date"] != null
                      ? data["date"].toString().split(" ").first
                      : ""),
                ],
              ),
            ],
          ),

          SizedBox(height: 12),

          /// AMOUNT BOX
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [

                Align(
                  alignment: Alignment.centerLeft,
                  child: Text("Amounts",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),

                SizedBox(height: 8),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Received Amount"),
                    Text("₹ ${data["paidAmount"] ?? 0}"),
                  ],
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Total Amount"),
                    Text("₹ ${data["totalAmount"] ?? 0}",
                        style: TextStyle(color: Colors.blue)),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(height: 10),

          if ((data["note"] ?? "").toString().isNotEmpty)
            Text("Transaction Description: ${data["note"]}"),
        ],
      ),
    );
  }
}