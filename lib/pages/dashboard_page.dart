import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'Home/Popup/pages/delivery_challan_page.dart';
import 'Home/Popup/pages/estimate_quotation_page.dart';
import 'Home/Popup/pages/payment_in_page.dart';
import 'Home/Popup/pages/payment_out_page.dart';
import 'Home/Popup/pages/purchase_order_page.dart';
import 'Home/Popup/pages/purchase_page.dart';
import 'Home/Popup/pages/purchase_return_page.dart';
import 'Home/Popup/pages/sale_invoice_page.dart';
import 'Home/Popup/pages/sale_order_page.dart';
import 'Home/Popup/pages/sale_return_page.dart';



class TransactionListPage extends StatefulWidget {
  @override
  _TransactionListPageState createState() => _TransactionListPageState();
}

class _TransactionListPageState extends State<TransactionListPage> {

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String searchQuery = "";
  String selectedType = "all";

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    if (user == null) {
      return Scaffold(
        body: Center(child: Text("User not logged in")),
      );
    }

    return Scaffold(
      backgroundColor: Color(0xFFE6EEF5),

      body: Column(
        children: [

          /// 🔍 SEARCH + FILTER
          Padding(
            padding: const EdgeInsets.all(12),
            child:Row(
              children: [

                /// 🔍 BIG SEARCH BAR (80%)
                Expanded(
                  flex: 4, // 🔥 बड़ा हिस्सा
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value.toLowerCase();
                      });
                    },
                    decoration: InputDecoration(
                      hintText: "Search customer...",
                      prefixIcon: Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),

                SizedBox(width: 8),

                /// 📦 SMALL DROPDOWN (20%)
                Expanded(
                  flex: 2, // 🔥 छोटा हिस्सा
                  child: Container(
                    height: 48, // fix height (important)
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        value: selectedType,
                        icon: Icon(Icons.keyboard_arrow_down, size: 18),
                        onChanged: (value) {
                          setState(() {
                            selectedType = value!;
                          });
                        },
                        items: [
                          "all",
                          "payment_in",
                          "payment_out",
                          "sale_return",
                          "purchase_return",
                          "purchase",
                          "purchase_order",
                          "delivery_challan",
                          "estimate_quotation",
                          "sale_order",
                          "sale_invoice"
                        ].map((type) {
                          return DropdownMenuItem(
                            value: type,
                            child: Text(
                              type.toUpperCase(),
                              overflow: TextOverflow.ellipsis, // 🔥 overflow fix
                              style: TextStyle(fontSize: 12), // छोटा text
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              ],
            )
          ),

          /// 🔽 TRANSACTION LIST
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection("users")
                  .doc(user.uid)
                  .collection("payment_in")
                  .orderBy("createdAt", descending: true)
                  .snapshots(),

              builder: (context, paymentSnap) {
                return StreamBuilder<QuerySnapshot>(
                  stream: _firestore
                      .collection("users")
                      .doc(user.uid)
                      .collection("payment_out")
                      .orderBy("createdAt", descending: true)
                      .snapshots(),

                  builder: (context, paymentOutSnap) {
                    return StreamBuilder<QuerySnapshot>(
                      stream: _firestore
                          .collection("users")
                          .doc(user.uid)
                          .collection("sale_return")
                          .orderBy("createdAt", descending: true)
                          .snapshots(),

                      builder: (context, saleSnap) {
                        return StreamBuilder<QuerySnapshot>(
                          stream: _firestore
                              .collection("users")
                              .doc(user.uid)
                              .collection("purchase_return")
                              .orderBy("createdAt", descending: true)
                              .snapshots(),

                          builder: (context, purchaseReturnSnap) {
                            return StreamBuilder<QuerySnapshot>(
                              stream: _firestore
                                  .collection("users")
                                  .doc(user.uid)
                                  .collection("purchase")
                                  .orderBy("createdAt", descending: true)
                                  .snapshots(),

                              builder: (context, purchaseSnap) {
                                return StreamBuilder<QuerySnapshot>(
                                  stream: _firestore
                                      .collection("users")
                                      .doc(user.uid)
                                      .collection("purchase_order")
                                      .orderBy("createdAt", descending: true)
                                      .snapshots(),

                                  builder: (context, purchaseOrderSnap) {
                                    return StreamBuilder<QuerySnapshot>(
                                      stream: _firestore
                                          .collection("users")
                                          .doc(user.uid)
                                          .collection("delivery_challan")
                                          .orderBy("createdAt", descending: true)
                                          .snapshots(),

                                      builder: (context, challanSnap) {
                                        return StreamBuilder<QuerySnapshot>(
                                          stream: _firestore
                                              .collection("users")
                                              .doc(user.uid)
                                              .collection("estimate_quotation")
                                              .orderBy("createdAt", descending: true)
                                              .snapshots(),

                                          builder: (context, estimateSnap) {
                                            return StreamBuilder<QuerySnapshot>(
                                              stream: _firestore
                                                  .collection("users")
                                                  .doc(user.uid)
                                                  .collection("SaleOrder")
                                                  .orderBy("createdAt", descending: true)
                                                  .snapshots(),

                                              builder: (context, saleOrderSnap) {
                                                return StreamBuilder<QuerySnapshot>(
                                                  stream: _firestore
                                                      .collection("users")
                                                      .doc(user.uid)
                                                      .collection("SaleInvoice")
                                                      .orderBy("createdAt", descending: true)
                                                      .snapshots(),

                                                  builder: (context, invoiceSnap) {

                                                    List<Map<String, dynamic>> allData = [];

                                                    /// ADD DATA (same as yours)
                                                    void addData(snapshot, type) {
                                                      if (snapshot.hasData) {
                                                        for (var doc in snapshot.data!.docs) {
                                                          var data = doc.data() as Map<String, dynamic>;
                                                          data["id"] = doc.id;
                                                          data["type"] = type;
                                                          allData.add(data);
                                                        }
                                                      }
                                                    }

                                                    addData(paymentSnap, "payment_in");
                                                    addData(paymentOutSnap, "payment_out");
                                                    addData(saleSnap, "sale_return");
                                                    addData(purchaseReturnSnap, "purchase_return");
                                                    addData(purchaseSnap, "purchase");
                                                    addData(purchaseOrderSnap, "purchase_order");
                                                    addData(challanSnap, "delivery_challan");
                                                    addData(estimateSnap, "estimate_quotation");
                                                    addData(saleOrderSnap, "sale_order");
                                                    addData(invoiceSnap, "sale_invoice");

                                                    /// SORT
                                                    allData.sort((a, b) {
                                                      Timestamp? aDate = a["createdAt"];
                                                      Timestamp? bDate = b["createdAt"];
                                                      if (aDate == null || bDate == null) return 0;
                                                      return bDate.compareTo(aDate);
                                                    });

                                                    /// 🔍 FILTER
                                                    List<Map<String, dynamic>> filteredData =
                                                    allData.where((item) {

                                                      String name =
                                                      (item["customerName"] ?? "").toLowerCase();
                                                      String type = item["type"];

                                                      bool matchesSearch =
                                                      name.contains(searchQuery);

                                                      bool matchesType =
                                                          selectedType == "all" ||
                                                              type == selectedType;

                                                      return matchesSearch && matchesType;

                                                    }).toList();

                                                    if (filteredData.isEmpty) {
                                                      return Center(
                                                          child: Text("No Transactions Found"));
                                                    }

                                                    return ListView.builder(
                                                      itemCount: filteredData.length,
                                                      itemBuilder: (context, index) {
                                                        var data = filteredData[index];

                                                        return GestureDetector(
                                                          onTap: () {
                                                            String type = data["type"];

                                                            if (type == "payment_in") {
                                                              Navigator.push(context,
                                                                  MaterialPageRoute(
                                                                      builder: (_) => PaymentInPage(
                                                                        saleData: data,
                                                                      )));
                                                            }

                                                            else if (type == "payment_out") {
                                                              Navigator.push(context,
                                                                  MaterialPageRoute(
                                                                      builder: (_) => PaymentOutPageScreen(
                                                                        saleData: data,
                                                                      )));
                                                            }

                                                            else if (type == "sale_return") {
                                                              Navigator.push(context,
                                                                  MaterialPageRoute(
                                                                      builder: (_) => SaleReturnPage(saleData: data)));
                                                            }

                                                            else if (type == "purchase_return") {
                                                              Navigator.push(context,
                                                                  MaterialPageRoute(
                                                                      builder: (_) => PurchaseReturnPage(saleData: data)));
                                                            }

                                                            else if (type == "purchase") {
                                                              Navigator.push(context,
                                                                  MaterialPageRoute(
                                                                      builder: (_) => PurchasePage(saleData: data)));
                                                            }

                                                            else if (type == "purchase_order") {
                                                              Navigator.push(context,
                                                                  MaterialPageRoute(
                                                                      builder: (_) => PurchaseOrderPage(saleData: data)));
                                                            }

                                                            else if (type == "delivery_challan") {
                                                              Navigator.push(context,
                                                                  MaterialPageRoute(
                                                                      builder: (_) => DeliveryChallanPage(saleData: data)));
                                                            }

                                                            else if (type == "estimate_quotation") {
                                                              Navigator.push(context,
                                                                  MaterialPageRoute(
                                                                      builder: (_) => EstimateQuotationPage(saleData: data)));
                                                            }

                                                            else if (type == "sale_order") {
                                                              Navigator.push(context,
                                                                  MaterialPageRoute(
                                                                      builder: (_) => SaleOrderPage(saleData: data)));
                                                            }

                                                            else if (type == "sale_invoice") {
                                                              Navigator.push(context,
                                                                  MaterialPageRoute(
                                                                      builder: (_) => SaleInvoicePage(saleData: data)));
                                                            }
                                                          },
                                                          child: transactionCardUI(data),
                                                        );
                                                      },
                                                    );
                                                  },
                                                );
                                              },
                                            );
                                          },
                                        );
                                      },
                                    );
                                  },
                                );
                              },
                            );
                          },
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget transactionCardUI(Map<String, dynamic> data) {
    String name = data["customerName"] ?? "";
    double amount = (data["totalAmount"] ?? 0).toDouble();
    int receiptNo = data["receiptNo"] ?? 0;
    String type = data["type"];

    DateTime date = DateTime.now();
    if (data["date"] != null) {
      try {
        date = DateTime.parse(data["date"]);
      } catch (e) {}
    }

    String badgeText;
    Color badgeColor;

    if (type == "payment_out") {
      badgeText = "PAYMENT-OUT";
      badgeColor = Colors.red;
    } else if (type == "sale_return") {
      badgeText = "CREDIT NOTE";
      badgeColor = Colors.blue;
    } else if (type == "purchase_return") {
      badgeText = "PURCHASE RETURN";
      badgeColor = Colors.redAccent;
    } else if (type == "purchase") {
      badgeText = "PURCHASE";
      badgeColor = Colors.red;
    } else if (type == "purchase_order") {
      badgeText = "PURCHASE ORDER";
      badgeColor = Colors.deepOrange;
    } else if (type == "delivery_challan") {
      badgeText = "DELIVERY CHALLAN";
      badgeColor = Colors.orange;
    } else if (type == "estimate_quotation") {
      badgeText = "ESTIMATE / QUOTATION";
      badgeColor = Colors.purple;
    } else if (type == "sale_order") {
      badgeText = "SALE ORDER";
      badgeColor = Colors.teal;
    } else if (type == "sale_invoice") {
      badgeText = "SALE INVOICE";
      badgeColor = Colors.indigo;
    } else {
      badgeText = "PAYMENT-IN";
      badgeColor = Colors.green;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Container(
        padding: EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(name,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text("#$receiptNo", style: TextStyle(color: Colors.grey)),
                    Text(DateFormat('dd MMM, yy').format(date),
                        style: TextStyle(color: Colors.grey)),
                  ],
                )
              ],
            ),

            SizedBox(height: 8),

            Container(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: badgeColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                badgeText,
                style: TextStyle(
                    color: badgeColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 12),
              ),
            ),

            SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Total", style: TextStyle(color: Colors.grey)),
                    Text("₹ ${amount.toStringAsFixed(2)}",
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              ],
            )
          ],
        ),
      ),
    );
  }
}