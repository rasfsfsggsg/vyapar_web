import 'package:flutter/material.dart';
import 'widgets/pl_header.dart';
import 'widgets/pl_section.dart';

class ProfitLossPage extends StatelessWidget {
  const ProfitLossPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xfff4f6f9),
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(100),
        child: PLHeader(),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _topCards(),
            PLSection(title: "Particulars", items: particulars),
            PLSection(title: "Stocks", items: stocks),
            PLSection(title: "Direct Expenses (-)", items: directExpenses),
            PLSection(title: "Tax Payable (-)", items: taxPayable),
            PLSection(title: "Tax Receivable (+)", items: taxReceivable),
            _highlight("Gross Profit"),
            PLSection(title: "Other Income (+)", items: otherIncome),
            PLSection(title: "Indirect Expenses (-)", items: indirectExpenses),
            _highlight("Net Profit"),
          ],
        ),
      ),
    );
  }

  Widget _topCards() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          _card("Gross Profit"),
          SizedBox(width: 10),
          _card("Net Profit"),
        ],
      ),
    );
  }

  Widget _card(String title) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: Colors.grey)),
            SizedBox(height: 5),
            Text("₹ 0.00",
                style: TextStyle(
                    color: Colors.green,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _highlight(String title) {
    return Container(
      width: double.infinity,
      color: Colors.green.withOpacity(0.2),
      padding: EdgeInsets.all(12),
      child: Text(
        "$title    ₹ 0.00",
        style: TextStyle(
            color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16),
      ),
    );
  }
}

// ================= DATA =================

final particulars = [
  PLItem("Sale (+)", true),
  PLItem("Sale FA (+)", true),
  PLItem("Cr. Note/Sale Return (-)", false),
  PLItem("Purchase (-)", false),
  PLItem("Purchase FA (-)", false),
  PLItem("Dr. Note/Purchase Return (+)", true),
  PLItem("Payment Out Discount (+)", true),
];

final stocks = [
  PLItem("Opening Stock (-)", false),
  PLItem("Closing Stock (+)", true),
  PLItem("Opening FA Stock (-)", false),
  PLItem("Closing FA Stock (+)", true),
];

final directExpenses = [
  PLItem("Other Direct Expense", false),
  PLItem("Payment In Discount", false),
];

final taxPayable = [
  PLItem("GST Payable", false),
  PLItem("TCS Payable", false),
  PLItem("TDS Payable", false),
];

final taxReceivable = [
  PLItem("GST Receivable", true),
  PLItem("TCS Receivable", true),
  PLItem("TDS Receivable", true),
];

final otherIncome = [
  PLItem("Other Income", true),
];

final indirectExpenses = [
  PLItem("Other Expense", false),
  PLItem("Loan Interest Expense", false),
  PLItem("Loan Processing Fee Expense", false),
  PLItem("Charges on Loan Expense", false),
];