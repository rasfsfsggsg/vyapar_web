import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'Popup/pages/delivery_challan_page.dart';
import 'Popup/pages/payment_in_page.dart';
import 'Popup/pages/payment_out_page.dart'; // ✅ NEW
import 'Popup/pages/sale_return_page.dart';
import 'Popup/pages/purchase_return_page.dart';
import 'Popup/pages/estimate_quotation_page.dart';
import 'Popup/pages/sale_order_page.dart';
import 'Popup/pages/sale_invoice_page.dart';
import 'Popup/pages/purchase_page.dart';
import 'Popup/pages/purchase_order_page.dart';

class TransactionListPage extends StatelessWidget {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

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
      appBar: AppBar(
        title: Text("Transactions"),
        backgroundColor: Colors.blue,
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection("users")
            .doc(user.uid)
            .collection("payments")
            .orderBy("createdAt", descending: true)
            .snapshots(),

        builder: (context, paymentSnap) {
          return StreamBuilder<QuerySnapshot>(
            stream: _firestore
                .collection("users")
                .doc(user.uid)
                .collection("payment_out") // ✅ NEW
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

                                              /// PAYMENT IN
                                              if (paymentSnap.hasData) {
                                                for (var doc in paymentSnap.data!.docs) {
                                                  var data = doc.data() as Map<String, dynamic>;
                                                  data["id"] = doc.id;
                                                  data["type"] = "payment_in";
                                                  allData.add(data);
                                                }
                                              }

                                              /// PAYMENT OUT ✅ NEW
                                              if (paymentOutSnap.hasData) {
                                                for (var doc in paymentOutSnap.data!.docs) {
                                                  var data = doc.data() as Map<String, dynamic>;
                                                  data["id"] = doc.id;
                                                  data["type"] = "payment_out";
                                                  allData.add(data);
                                                }
                                              }

                                              /// SALE RETURN
                                              if (saleSnap.hasData) {
                                                for (var doc in saleSnap.data!.docs) {
                                                  var data = doc.data() as Map<String, dynamic>;
                                                  data["id"] = doc.id;
                                                  data["type"] = "sale_return";
                                                  allData.add(data);
                                                }
                                              }

                                              /// PURCHASE RETURN
                                              if (purchaseReturnSnap.hasData) {
                                                for (var doc in purchaseReturnSnap.data!.docs) {
                                                  var data = doc.data() as Map<String, dynamic>;
                                                  data["id"] = doc.id;
                                                  data["type"] = "purchase_return";
                                                  allData.add(data);
                                                }
                                              }

                                              /// PURCHASE
                                              if (purchaseSnap.hasData) {
                                                for (var doc in purchaseSnap.data!.docs) {
                                                  var data = doc.data() as Map<String, dynamic>;
                                                  data["id"] = doc.id;
                                                  data["type"] = "purchase";
                                                  allData.add(data);
                                                }
                                              }

                                              /// PURCHASE ORDER
                                              if (purchaseOrderSnap.hasData) {
                                                for (var doc in purchaseOrderSnap.data!.docs) {
                                                  var data = doc.data() as Map<String, dynamic>;
                                                  data["id"] = doc.id;
                                                  data["type"] = "purchase_order";
                                                  allData.add(data);
                                                }
                                              }

                                              /// DELIVERY CHALLAN
                                              if (challanSnap.hasData) {
                                                for (var doc in challanSnap.data!.docs) {
                                                  var data = doc.data() as Map<String, dynamic>;
                                                  data["id"] = doc.id;
                                                  data["type"] = "delivery_challan";
                                                  allData.add(data);
                                                }
                                              }

                                              /// ESTIMATE
                                              if (estimateSnap.hasData) {
                                                for (var doc in estimateSnap.data!.docs) {
                                                  var data = doc.data() as Map<String, dynamic>;
                                                  data["id"] = doc.id;
                                                  data["type"] = "estimate_quotation";
                                                  allData.add(data);
                                                }
                                              }

                                              /// SALE ORDER
                                              if (saleOrderSnap.hasData) {
                                                for (var doc in saleOrderSnap.data!.docs) {
                                                  var data = doc.data() as Map<String, dynamic>;
                                                  data["id"] = doc.id;
                                                  data["type"] = "sale_order";
                                                  allData.add(data);
                                                }
                                              }

                                              /// SALE INVOICE
                                              if (invoiceSnap.hasData) {
                                                for (var doc in invoiceSnap.data!.docs) {
                                                  var data = doc.data() as Map<String, dynamic>;
                                                  data["id"] = doc.id;
                                                  data["type"] = "sale_invoice";
                                                  allData.add(data);
                                                }
                                              }

                                              if (allData.isEmpty) {
                                                return Center(child: Text("No Transactions Found"));
                                              }

                                              allData.sort((a, b) {
                                                Timestamp? aDate = a["createdAt"];
                                                Timestamp? bDate = b["createdAt"];
                                                if (aDate == null || bDate == null) return 0;
                                                return bDate.compareTo(aDate);
                                              });

                                              return ListView.builder(
                                                itemCount: allData.length,
                                                itemBuilder: (context, index) {
                                                  var data = allData[index];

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