import 'package:flutter/material.dart';
import 'setting_tile.dart';

class TransactionPrefix extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade200,
      margin: EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle("Transaction Prefix"),
          SettingTile(title: "Invoice Prefix", showSwitch: false),
          SettingTile(title: "Estimate Prefix", showSwitch: false),
          SettingTile(title: "Payment Prefix", showSwitch: false),
          SettingTile(title: "Order Prefix", showSwitch: false),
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