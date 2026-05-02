import 'dart:async';
import 'package:flutter/material.dart';

// 🔥 FIREBASE
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// 🔹 Import all pages
import 'Home/Popup/pages/payment_in_page.dart';
import 'Home/Popup/pages/sale_return_page.dart';
import 'Home/Popup/pages/delivery_challan_page.dart';
import 'Home/Popup/pages/estimate_quotation_page.dart';
import 'Home/Popup/pages/sale_order_page.dart';
import 'Home/Popup/pages/sale_invoice_page.dart';
import 'Home/Popup/pages/purchase_page.dart';
import 'Home/Popup/pages/payment_out_page.dart';
import 'Home/Popup/pages/purchase_return_page.dart';
import 'Home/Popup/pages/purchase_order_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Map<String, dynamic>? userData;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  /// 🔥 FETCH DATA
  Future<void> fetchData() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final doc = await _firestore
        .collection("users")
        .doc(user.phoneNumber)
        .get();

    if (doc.exists) {
      setState(() {
        userData = doc.data();
      });
    }
  }

  ////////////////////////////////////////////////////////////
  /// 🔥 LIGHT BLUE BUSINESS CARD
  ////////////////////////////////////////////////////////////
  Widget businessCard() {
    if (userData == null) return const SizedBox();

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      height: 170,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),

        /// 🔥 LIGHT BLUE GRADIENT
        gradient: const LinearGradient(
          colors: [
            Color(0xFFB3D8FF),
            Color(0xFF6FB7FF),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),

        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.25),
            blurRadius: 15,
            offset: const Offset(0, 8),
          )
        ],
      ),

      child: Row(
        children: [

          /// 🔹 LEFT SIDE INFO
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                /// COMPANY NAME
                Text(
                  userData!["companyName"] ?? "My Company",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),

                const SizedBox(height: 10),

                /// PHONE
                Row(
                  children: [
                    const Icon(Icons.phone, color: Colors.white, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      userData!["phone1"] ?? "",
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                /// EMAIL
                if ((userData!["email"] ?? "").isNotEmpty)
                  Row(
                    children: [
                      const Icon(Icons.email, color: Colors.white, size: 16),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          userData!["email"],
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),

                const SizedBox(height: 6),

                /// ADDRESS
                if ((userData!["address"] ?? "").isNotEmpty)
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          color: Colors.white, size: 16),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          userData!["address"],
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),

          /// 🔹 RIGHT LOGO
          Container(
            height: 65,
            width: 65,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.6)),
            ),
            child: userData!["signatureUrl"] != null
                ? ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                userData!["signatureUrl"],
                fit: BoxFit.cover,
              ),
            )
                : const Icon(Icons.business, color: Colors.blue),
          )
        ],
      ),
    );
  }

  ////////////////////////////////////////////////////////////
  /// 🔹 UI
  ////////////////////////////////////////////////////////////
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,

      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFEEF4FF),
              Color(0xFFDCE8FF),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [

              const SizedBox(height: 10),

              /// 🔥 UPDATED CARD
              businessCard(),

              const SizedBox(height: 10),

              const Text(
                "Dashboard",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),

              const SizedBox(height: 15),

              /// 🔹 GRID
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: GridView.count(
                    crossAxisCount: 3,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    children: [
                      _homeCard(context, Icons.payment, "Payment-In", PaymentInPage()),
                      _homeCard(context, Icons.keyboard_return, "Sale Return", const SaleReturnPage()),
                      _homeCard(context, Icons.local_shipping, "Delivery", const DeliveryChallanPage()),
                      _homeCard(context, Icons.calculate, "Estimate", const EstimateQuotationPage()),
                      _homeCard(context, Icons.assignment, "Sale Order", const SaleOrderPage()),
                      _homeCard(context, Icons.receipt, "Invoice", const SaleInvoicePage()),
                      _homeCard(context, Icons.shopping_cart, "Purchase", const PurchasePage()),
                      _homeCard(context, Icons.account_balance_wallet, "Payment-Out", const PaymentOutPageScreen()),
                      _homeCard(context, Icons.keyboard_return, "Return", const PurchaseReturnPage()),
                      _homeCard(context, Icons.assignment, "Order", const PurchaseOrderPage()),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      /// 🔹 FAB
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => PaymentInPage()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  ////////////////////////////////////////////////////////////
  /// 🔹 GRID CARD
  ////////////////////////////////////////////////////////////
  Widget _homeCard(BuildContext context, IconData icon, String title, Widget page) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(0.15),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 26, color: Colors.blue),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}