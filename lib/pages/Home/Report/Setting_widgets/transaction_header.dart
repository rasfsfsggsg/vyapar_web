import 'package:flutter/material.dart';
import 'setting_tile.dart';

class TransactionHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle("Transaction Header"),
          SettingTile(title: "Invoice/Bill Number", value: true),
          SettingTile(title: "Cash Sale by default"),
          SettingTile(title: "Billing name of Parties"),
          SettingTile(title: "PO Details (of customer)"),
          SettingTile(title: "Add Time On Transactions"),
        ],
      ),
    );
  }

  Widget sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Text(
        text,
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }
}