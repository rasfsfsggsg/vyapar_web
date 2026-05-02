import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class SaleReportTab extends StatefulWidget {
  const SaleReportTab({super.key});

  @override
  State<SaleReportTab> createState() => _SaleReportTabState();
}

class _SaleReportTabState extends State<SaleReportTab> {

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  double totalSales = 0;
  int totalStockSold = 0;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchSalesData();
  }

  Future<void> fetchSalesData() async {
    final user = _auth.currentUser;

    if (user == null) return;

    final snapshot = await _firestore
        .collection("users")
        .doc(user.uid)
        .collection("SaleInvoice")
        .get();

    double sales = 0;
    int stock = 0;

    for (var doc in snapshot.docs) {
      var data = doc.data();

      // 💰 Total Sales
      sales += (data["totalAmount"] ?? 0).toDouble();

      // 📦 Total Stock Sold
      if (data["items"] != null) {
        for (var item in data["items"]) {
          stock += (item["qty"] ?? 0) as int;
        }
      }
    }

    setState(() {
      totalSales = sales;
      totalStockSold = stock;
      isLoading = false;
    });
  }

  /// 📄 Generate PDF
  Future<void> generatePDF() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [

              pw.Text("Sale Report",
                  style: pw.TextStyle(fontSize: 24)),

              pw.SizedBox(height: 20),

              pw.Text("Total Sales: ₹ ${totalSales.toStringAsFixed(2)}"),
              pw.Text("Total Stock Sold: $totalStockSold"),

            ],
          );
        },
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: "sale_report.pdf",
    );
  }

  @override
  Widget build(BuildContext context) {

    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          /// 🧾 Title
          const Text(
            "Sale Report",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 20),

          /// 💰 Total Sales Card
          Card(
            child: ListTile(
              title: const Text("Total Sales"),
              subtitle: Text("₹ ${totalSales.toStringAsFixed(2)}"),
            ),
          ),

          const SizedBox(height: 10),

          /// 📦 Total Stock Sold
          Card(
            child: ListTile(
              title: const Text("Total Stock Sold"),
              subtitle: Text("$totalStockSold Items"),
            ),
          ),

          const Spacer(),

          /// 📄 Share PDF Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: generatePDF,
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text("Share PDF Report"),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}