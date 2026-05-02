import 'package:flutter/material.dart';
import 'setting_tile.dart';

class MoreFeatures extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade200,
      margin: EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle("More Transaction Features"),
          ListTile(
            title: Text("Share Transaction as"),
            trailing: Text("Ask me Everytime"),
          ),
          SettingTile(title: "Passcode for edit/delete"),
          SettingTile(title: "Discount during Payment"),
          SettingTile(title: "Link Payments to Invoices"),
          SettingTile(
              title: "Due Dates and Payment terms",
              showSwitch: false),
          SettingTile(title: "Enable Invoice Preview", value: true),
          SettingTile(title: "Additional Fields", showSwitch: false),
          SettingTile(title: "Transportation Details", showSwitch: false),
          SettingTile(title: "Additional Charges", showSwitch: false),
          SettingTile(title: "Show Profit while making Sale Invoice"),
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