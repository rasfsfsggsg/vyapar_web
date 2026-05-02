import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/widgets.dart' as pw;

class InvoiceUtils4 {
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
          "${dir.path}/estimate_${DateTime.now().millisecondsSinceEpoch}.png");

      await file.writeAsBytes(imageBytes);
      return file;
    } catch (e) {
      print("Image Error: $e");
      return null;
    }
  }

  /// =========================
  /// 📄 PDF GENERATE
  /// =========================
  static Future<File?> generatePDF({
    required Map<String, dynamic> data,
  }) async {
    try {
      final pdf = pw.Document();

      List items = data["items"] ?? [];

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
                          pw.Text("Estimate No."),
                          pw.Text("${data["receiptNo"]}"),
                        ],
                      ),
                    ],
                  ),

                  pw.SizedBox(height: 10),

                  /// TITLE
                  pw.Center(
                    child: pw.Text("Estimate / Quotation",
                        style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold)),
                  ),

                  pw.SizedBox(height: 10),

                  /// CUSTOMER
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text("Bill To:"),
                          pw.Text(data["customerName"] ?? "",
                              style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold)),
                          pw.Text(data["phone"] ?? ""),
                        ],
                      ),

                      pw.Text(data["date"]
                          ?.toString()
                          .split(" ")
                          .first ??
                          ""),
                    ],
                  ),

                  pw.SizedBox(height: 10),

                  /// ITEMS TABLE
                  pw.Table(
                    border: pw.TableBorder.all(),
                    children: [
                      /// HEADER
                      pw.TableRow(
                        children: [
                          pw.Text("Item"),
                          pw.Text("Qty"),
                          pw.Text("Price"),
                          pw.Text("Amount"),
                        ],
                      ),

                      /// DATA
                      ...items.map<pw.TableRow>((item) {
                        double price =
                        (item["salePrice"] ?? 0).toDouble();
                        double qty = (item["qty"] ?? 1).toDouble();
                        double discount =
                        (item["discount"] ?? 0).toDouble();

                        double total = (price * qty) - discount;

                        return pw.TableRow(
                          children: [
                            pw.Text(item["itemName"] ?? ""),
                            pw.Text("$qty"),
                            pw.Text("₹ $price"),
                            pw.Text("₹ ${total.toStringAsFixed(2)}"),
                          ],
                        );
                      }).toList(),
                    ],
                  ),

                  pw.SizedBox(height: 10),

                  /// TOTAL
                  pw.Align(
                    alignment: pw.Alignment.centerRight,
                    child: pw.Text(
                      "Total: ₹ ${data["totalAmount"]}",
                      style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold),
                    ),
                  ),

                  pw.SizedBox(height: 10),

                  if ((data["note"] ?? "").toString().isNotEmpty)
                    pw.Text("Note: ${data["note"]}"),
                ],
              ),
            );
          },
        ),
      );

      final dir = await getApplicationDocumentsDirectory();
      final file = File("${dir.path}/estimate.pdf");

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
  /// 🎨 UI (IMAGE)
  /// =========================
  static Widget _invoiceUI(Map<String, dynamic> data) {
    List items = data["items"] ?? [];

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
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(data["companyPhone"] ?? ""),
                ],
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text("Estimate No."),
                  Text("${data["receiptNo"]}"),
                ],
              ),
            ],
          ),

          SizedBox(height: 10),

          /// TITLE
          Center(
            child: Text("Estimate / Quotation",
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold)),
          ),

          SizedBox(height: 10),

          /// CUSTOMER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Bill To:"),
                  Text(data["customerName"] ?? "",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(data["phone"] ?? ""),
                ],
              ),
              Text(data["date"]
                  ?.toString()
                  .split(" ")
                  .first ??
                  ""),
            ],
          ),

          SizedBox(height: 10),

          /// ITEMS
          Column(
            children: items.map<Widget>((item) {
              double price = (item["salePrice"] ?? 0).toDouble();
              double qty = (item["qty"] ?? 1).toDouble();
              double discount =
              (item["discount"] ?? 0).toDouble();

              double total = (price * qty) - discount;

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text(item["itemName"])),
                  Text("$qty x $price"),
                  Text("₹ ${total.toStringAsFixed(2)}"),
                ],
              );
            }).toList(),
          ),

          Divider(),

          /// TOTAL
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              "Total: ₹ ${data["totalAmount"]}",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),

          SizedBox(height: 10),

          if ((data["note"] ?? "").toString().isNotEmpty)
            Text("Note: ${data["note"]}"),
        ],
      ),
    );
  }
}