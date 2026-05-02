import 'package:flutter/material.dart';
import 'setting_tile.dart';

class ItemsTable extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade200,
      margin: EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle("Items Table"),
          SettingTile(
              title: "Allow Inclusive/Exclusive tax on Rate (Price/unit)",
              value: true),
          SettingTile(title: "Display Purchase Price", value: true),
          SettingTile(title: "Free Item quantity"),
          SettingTile(title: "Count", value: true),
          SettingTile(title: "Barcode scanning for items"),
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