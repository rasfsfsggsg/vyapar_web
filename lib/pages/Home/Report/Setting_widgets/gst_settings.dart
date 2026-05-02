import 'package:flutter/material.dart';
import 'setting_tile.dart';

class GstSettings extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade200,
      margin: EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle("GST Settings"),
          SettingTile(title: "Enable GST", value: true),
          SettingTile(title: "GST Type"),
          SettingTile(title: "GSTIN of Business"),
          SettingTile(title: "Apply GST on Items", value: true),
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