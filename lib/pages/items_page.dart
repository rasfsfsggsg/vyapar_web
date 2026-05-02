import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'Home/item/Add_Item_Page.dart';

class ItemsPage extends StatefulWidget {
  const ItemsPage({super.key});

  @override
  State<ItemsPage> createState() => _ItemsPageState();
}

class _ItemsPageState extends State<ItemsPage> {
  String searchText = "";

  String companyName = "";
  String phone = "";

  @override
  void initState() {
    super.initState();
    fetchUserData();
  }

  /// 🔥 USER DATA FETCH (Company + Phone)
  Future<void> fetchUserData() async {
    final user = FirebaseAuth.instance.currentUser;

    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .get();

    setState(() {
      companyName = doc['companyName'] ?? "";
      phone = doc['phone1'] ?? "";
    });
  }

  /// 🔥 ITEMS STREAM
  Stream<QuerySnapshot> getItems() {
    final user = FirebaseAuth.instance.currentUser;

    return FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .collection("items")
        .orderBy("createdAt", descending: true)
        .snapshots();
  }

  /// 🗑 DELETE ITEM
  Future<void> deleteItem(String id) async {
    final user = FirebaseAuth.instance.currentUser;

    await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .collection("items")
        .doc(id)
        .delete();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Item Deleted ❌")),
    );
  }

  /// 📄 PDF + SHARE
  Future<void> shareItem(Map<String, dynamic> item) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) => pw.Container(
          padding: const pw.EdgeInsets.all(20),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [

              /// 🏢 COMPANY INFO
              pw.Text(companyName,
                  style: pw.TextStyle(
                      fontSize: 18, fontWeight: pw.FontWeight.bold)),

              pw.Text("Mobile: $phone"),

              pw.Divider(),

              pw.SizedBox(height: 10),

              pw.Text("ITEM DETAILS",
                  style: pw.TextStyle(
                      fontSize: 20, fontWeight: pw.FontWeight.bold)),

              pw.SizedBox(height: 15),

              _pdfRow("Item Name", item['itemName']),
              _pdfRow("Sale Price", "₹${item['salePrice']}"),
              _pdfRow("Purchase Price", "₹${item['purchasePrice']}"),
              _pdfRow("Stock", "${item['openingStock']}"),
              _pdfRow("Unit", "${item['unitValue']}"),
              _pdfRow("Discount", "${item['discount']}%"),
            ],
          ),
        ),
      ),
    );

    final dir = await getTemporaryDirectory();
    final file = File("${dir.path}/${item['itemName']}.pdf");

    await file.writeAsBytes(await pdf.save());

    await Share.shareXFiles([XFile(file.path)]);
  }

  pw.Widget _pdfRow(String title, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 5),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(title,
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.Text(value),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade50,

      body: SafeArea(
        child: Column(
          children: [

            /// 🔍 SEARCH
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                onChanged: (val) {
                  setState(() {
                    searchText = val.toLowerCase();
                  });
                },
                decoration: InputDecoration(
                  hintText: "Search Items...",
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            /// ➕ ADD BUTTON
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => AddItemPage1()),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text("Add New Item"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                ),
              ),
            ),

            const SizedBox(height: 10),

            /// 📦 LIST
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: getItems(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  var docs = snapshot.data!.docs;

                  docs = docs.where((doc) {
                    String name =
                    doc['itemName'].toString().toLowerCase();
                    return name.contains(searchText);
                  }).toList();

                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      var item =
                      docs[index].data() as Map<String, dynamic>;
                      item['id'] = docs[index].id;

                      return _card(item);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 🎨 CARD
  Widget _card(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          /// 🔹 TOP
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(item['itemName'],
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),

              Row(
                children: [

                  /// 🗑 DELETE
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => deleteItem(item['id']),
                  ),

                  CircleAvatar(
                    radius: 14,
                    backgroundColor: Colors.blue,
                    child: Text(
                      item['itemName'][0].toUpperCase(),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              )
            ],
          ),

          const SizedBox(height: 6),

          Text(item['unitValue'] ?? "",
              style: const TextStyle(fontSize: 12, color: Colors.grey)),

          const SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _data("Sale Price", "₹${item['salePrice']}"),
              _data("Purchase", "₹${item['purchasePrice']}"),
              _data("In Stock", "${item['openingStock']}"),
            ],
          ),

          const SizedBox(height: 6),

          Text("Discount: ${item['discount']}%"),

          const SizedBox(height: 10),

          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => shareItem(item),
              icon: const Icon(Icons.share, color: Colors.blue),
              label: const Text("Share"),
            ),
          )
        ],
      ),
    );
  }

  Widget _data(String t, String v) {
    return Column(
      children: [
        Text(t, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        Text(v, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}