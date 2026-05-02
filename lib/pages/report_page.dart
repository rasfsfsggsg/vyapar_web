import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReportPage extends StatelessWidget {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Widget reportCard(String title, double amount, IconData icon, Color color) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 8),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title),
              Text(
                "₹ ${amount.toStringAsFixed(2)}",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    if (user == null) {
      return Scaffold(
        body: Center(child: Text("User not logged in")),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text("Reports")),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [

            /// 🔥 PAYMENT IN DATA
            StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection("users")
                  .doc(user.uid)
                  .collection("payment_in")
                  .snapshots(),
              builder: (context, snapshot) {

                if (!snapshot.hasData) {
                  return CircularProgressIndicator();
                }

                double totalReceived = 0;

                for (var doc in snapshot.data!.docs) {
                  totalReceived += (doc["paidAmount"] ?? 0).toDouble();
                }

                return Column(
                  children: [

                    /// MAIN CARD
                    Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: Colors.teal,
                      ),
                      child: Column(
                        children: [
                          Text("Total Payment In",
                              style: TextStyle(color: Colors.white)),
                          Text(
                            "₹ ${totalReceived.toStringAsFixed(2)}",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),

                    reportCard(
                      "Payment Received",
                      totalReceived,
                      Icons.payments,
                      Colors.teal,
                    ),
                  ],
                );
              },
            ),

            SizedBox(height: 20),

            /// 🔥 SALE RETURN DATA
            StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection("users")
                  .doc(user.uid)
                  .collection("sale_return")
                  .snapshots(),
              builder: (context, snapshot) {

                if (!snapshot.hasData) {
                  return CircularProgressIndicator();
                }

                double totalAmount = 0;
                double totalPaid = 0;
                double totalBalance = 0;

                for (var doc in snapshot.data!.docs) {
                  totalAmount += (doc["totalAmount"] ?? 0).toDouble();
                  totalPaid += (doc["paidAmount"] ?? 0).toDouble();
                  totalBalance += (doc["balanceDue"] ?? 0).toDouble();
                }

                return Column(
                  children: [

                    /// MAIN CARD
                    Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: Colors.redAccent,
                      ),
                      child: Column(
                        children: [
                          Text("Sale Return",
                              style: TextStyle(color: Colors.white)),
                          Text(
                            "₹ ${totalAmount.toStringAsFixed(2)}",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),

                    /// DETAIL CARDS
                    reportCard(
                      "Total Amount",
                      totalAmount,
                      Icons.receipt,
                      Colors.red,
                    ),

                    reportCard(
                      "Total Paid",
                      totalPaid,
                      Icons.payments,
                      Colors.green,
                    ),

                    reportCard(
                      "Total Balance",
                      totalBalance,
                      Icons.account_balance_wallet,
                      Colors.orange,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}