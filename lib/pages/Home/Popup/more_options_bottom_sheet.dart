import 'package:flutter/material.dart';

// 🔹 Import all pages
import 'Option/bank_accounts_page.dart';
import 'Option/day_book_page.dart';
import 'Option/all_transactions_page.dart';
import 'Option/profit_loss_page.dart';
import 'Option/balance_sheet_page.dart';
import 'Option/billwise_page.dart';
import 'Option/print_settings_page.dart';
import 'Option/sms_settings_page.dart';

class MoreOptionsBottomSheet {
  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return _MoreOptionsContent();
      },
    );
  }
}

class _MoreOptionsContent extends StatelessWidget {
  const _MoreOptionsContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 🔹 Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "More Options",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              InkWell(
                onTap: () => Navigator.pop(context),
                child: Icon(Icons.close),
              )
            ],
          ),

          Divider(),

          SizedBox(height: 10),

          // 🔹 Grid Options
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            mainAxisSpacing: 20,
            crossAxisSpacing: 10,
            children: [
              OptionItem(
                icon: Icons.account_balance,
                title: "Bank Accounts",
                onTap: () => _open(context, BankAccountsPage()),
              ),
              OptionItem(
                icon: Icons.menu_book,
                title: "Day Book",
                onTap: () => _open(context, DayBookPage()),
              ),
              OptionItem(
                icon: Icons.description,
                title: "All Txns Report",
                onTap: () => _open(context, AllTransactionsPage()),
              ),
              OptionItem(
                icon: Icons.show_chart,
                title: "Profit & Loss",
                onTap: () => _open(context, ProfitLossPage()),
              ),
              OptionItem(
                icon: Icons.account_balance_wallet,
                title: "Balance Sheet",
                isPremium: true,
                onTap: () => _open(context, BalanceSheetPage()),
              ),
              OptionItem(
                icon: Icons.receipt_long,
                title: "Billwise PnL",
                isPremium: true,
                onTap: () => _open(context, BillwisePage()),
              ),
              OptionItem(
                icon: Icons.print,
                title: "Print Settings",
                onTap: () => _open(context, PrintSettingsPage()),
              ),
              OptionItem(
                icon: Icons.sms,
                title: "Txn SMS Settings",
                onTap: () => _open(context, SmsSettingsPage()),
              ),
            ],
          ),

          SizedBox(height: 20),
        ],
      ),
    );
  }

  // 🔹 Navigation Function
  void _open(BuildContext context, Widget page) {
    Navigator.pop(context); // close bottom sheet
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }
}

// 🔹 Option Item Widget
class OptionItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isPremium;
  final VoidCallback onTap;

  const OptionItem({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.isPremium = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Color(0xFFEAF2FB),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 26, color: Colors.black87),
              ),

              if (isPremium)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Colors.purple,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.workspace_premium,
                      size: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 6),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12),
          )
        ],
      ),
    );
  }
}