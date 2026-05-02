import 'package:flutter/material.dart';
import 'Setting_widgets/transaction_header.dart';
import 'Setting_widgets/items_table.dart';
import 'Setting_widgets/more_features.dart';
import 'Setting_widgets/gst_settings.dart';
import 'Setting_widgets/transaction_prefix.dart';

class TxnSettingsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Transaction"),
        leading: Icon(Icons.arrow_back),
        actions: [
          Icon(Icons.search),
          SizedBox(width: 10),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            TransactionHeader(),
            ItemsTable(),
            GstSettings(),          // ✅ NEW
            TransactionPrefix(),    // ✅ NEW
            MoreFeatures(),
          ],
        ),
      ),
    );
  }
}