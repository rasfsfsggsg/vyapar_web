import 'package:flutter/material.dart';
import 'package:vyapar/pages/Home/transaction_card_ui.dart';
import 'Popup/more_options_bottom.dart';
import 'Popup/more_options_bottom_sheet.dart';
import 'Popup/pages/sale_invoice_page.dart';
import 'Report/Txn_Settings.dart';
import 'Report/sale_report_page.dart';

class TransactionDetailsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFE6EEF5),

      body: SafeArea(
        child: Stack(
          children: [

            /// 🔥 MAIN CONTENT
            Column(
              children: [
                SizedBox(height: 10),

                /// 🔹 Quick Links Card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        GestureDetector(
                          onTap: () {
                            AddDetailsPage.show(context);
                          },
                          child: quickItem(Icons.add, "Add Txn", Colors.red),
                        ),

                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => SaleReportPage()),
                            );
                          },
                          child: quickItem(Icons.receipt_long, "Sale Report", Colors.blue),
                        ),

                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TxnSettingsPage(),
                              ),
                            );
                          },
                          child: quickItem(Icons.settings, "Txn Settings", Colors.blue),
                        ),

                        GestureDetector(
                          onTap: () {
                            MoreOptionsBottomSheet.show(context);
                          },
                          child: quickItem(Icons.arrow_forward_ios, "Show All", Colors.blue),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 16),

                /// 🔥 TRANSACTION LIST FULL HEIGHT
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: TransactionListPage(),
                  ),
                ),
              ],
            ),

            /// 🔴 FLOATING BUTTON (BOTTOM CENTER)
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SaleInvoicePage(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: StadiumBorder(),
                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                    elevation: 6,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.currency_rupee),
                      SizedBox(width: 6),
                      Text(
                        "Add New Sale",
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  /// 🔹 Quick Item Widget
  Widget quickItem(IconData icon, String text, Color color) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color),
        ),
        SizedBox(height: 6),
        Text(text, style: TextStyle(fontSize: 12)),
      ],
    );
  }
}