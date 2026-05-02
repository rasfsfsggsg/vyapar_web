import 'package:flutter/material.dart';

// 🔹 Import all 12 demo pages
import 'pages/payment_in_page.dart';
import 'pages/sale_return_page.dart';
import 'pages/delivery_challan_page.dart';
import 'pages/estimate_quotation_page.dart';
import 'pages/sale_order_page.dart';
import 'pages/sale_invoice_page.dart';
import 'pages/purchase_page.dart';
import 'pages/payment_out_page.dart';
import 'pages/purchase_return_page.dart';
import 'pages/purchase_order_page.dart';

// 🔹 Add Details Page
class AddDetailsPage {
  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _AddTxnBottomSheet(),
    );
  }
}

// 🔹 Bottom Sheet Popup for Add Transaction
class _AddTxnBottomSheet extends StatelessWidget {
  const _AddTxnBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;

    return DraggableScrollableSheet(
      initialChildSize: 0.55, // Half-screen initially
      minChildSize: 0.4,
      maxChildSize: 0.9, // user can drag to almost full screen
      builder: (_, controller) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SingleChildScrollView(
            controller: controller,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Add Transaction",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.close),
                    ),
                  ],
                ),
                const Divider(),
                const SizedBox(height: 8),

                // Sale Transactions
                const Text("Sale Transactions", style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                _buildTxnGrid(context, [
                  _TxnItem(Icons.payment, "Payment-In", PaymentInPage()),
                  _TxnItem(Icons.keyboard_return, "Sale Return", SaleReturnPage()),
                  _TxnItem(Icons.local_shipping, "Delivery Challan", DeliveryChallanPage()),
                  _TxnItem(Icons.calculate, "Estimate/Quotation", EstimateQuotationPage()),
                  _TxnItem(Icons.assignment, "Sale Order", SaleOrderPage()),
                  _TxnItem(Icons.receipt, "Sale Invoice", SaleInvoicePage()),
                ]),

                const SizedBox(height: 16),

                // Purchase Transactions
                const Text("Purchase Transactions", style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                _buildTxnGrid(context, [
                  _TxnItem(Icons.shopping_cart, "Purchase", PurchasePage()),
                  _TxnItem(Icons.payment, "Payment-Out", PaymentOutPageScreen()),
                  _TxnItem(Icons.keyboard_return, "Purchase Return", PurchaseReturnPage()),
                  _TxnItem(Icons.assignment, "Purchase Order", PurchaseOrderPage()),
                ]),

                const SizedBox(height: 16),

                // Other Transactions
                const Text("Other Transactions", style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                _buildTxnGrid(context, [
                ]),

                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  // 🔹 Grid Builder
  Widget _buildTxnGrid(BuildContext context, List<_TxnItem> items) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      mainAxisSpacing: 12, // reduced spacing
      crossAxisSpacing: 8, // reduced spacing
      physics: const NeverScrollableScrollPhysics(),
      children: items.map((item) => _txnItem(context, item)).toList(),
    );
  }

  // 🔹 Single Transaction Item
  Widget _txnItem(BuildContext context, _TxnItem item) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context); // Close Bottom Sheet
        Navigator.push(context, MaterialPageRoute(builder: (_) => item.page));
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(10), // smaller padding
            decoration: BoxDecoration(
              color: const Color(0xFFEAF2FB),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(item.icon, color: Colors.black87, size: 24), // slightly smaller
          ),
          const SizedBox(height: 4), // smaller space between icon & text
          Text(
            item.title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Colors.black87),
          )
        ],
      ),
    );
  }
}

// 🔹 Transaction Item Model
class _TxnItem {
  final IconData icon;
  final String title;
  final Widget page;

  _TxnItem(this.icon, this.title, this.page);
}