import 'package:flutter/material.dart';

class AllTransactionsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFEDEDED),
      appBar: AppBar(
        backgroundColor: Color(0xFF0E7C9A),
        elevation: 0,
        leading: Icon(Icons.arrow_back, color: Colors.white),
        title: Text(
          "All Transactions",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          // CA Icon
          Container(
            margin: EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            padding: EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.upload_file, size: 14, color: Colors.blue),
                Text(
                  "CA",
                  style: TextStyle(fontSize: 8, color: Colors.black),
                )
              ],
            ),
          ),

          // PDF Button
          Container(
            margin: EdgeInsets.symmetric(horizontal: 4, vertical: 10),
            padding: EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Center(
              child: Text(
                "Pdf",
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ),

          // XLS Button
          Container(
            margin: EdgeInsets.only(right: 10, left: 4, top: 10, bottom: 10),
            padding: EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.green,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Center(
              child: Text(
                "Xls",
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ),
        ],
      ),

      body: Column(
        children: [
          // TOP FILTER BAR
          Container(
            color: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Column(
              children: [
                // Row 1
                Row(
                  children: [
                    Text(
                      "This month",
                      style: TextStyle(color: Colors.black87),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_drop_down, size: 20),

                    Spacer(),

                    Icon(Icons.calendar_today,
                        size: 18, color: Colors.blue),
                    SizedBox(width: 8),

                    Text("01/04/2026"),
                    SizedBox(width: 6),
                    Text("to"),
                    SizedBox(width: 6),
                    Text("30/04/2026"),
                  ],
                ),

                SizedBox(height: 10),
                Divider(height: 1),

                // Row 2
                SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      "All Transactions",
                      style: TextStyle(color: Colors.black87),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_drop_down, size: 20),
                  ],
                ),

                SizedBox(height: 10),
                Divider(height: 1),

                // Row 3
                SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      "Party Name",
                      style: TextStyle(color: Colors.blue),
                    ),
                    SizedBox(width: 10),
                    Text(
                      "All parties",
                      style: TextStyle(color: Colors.black87),
                    ),
                    Spacer(),
                    Icon(Icons.arrow_drop_down),
                  ],
                ),
              ],
            ),
          ),

          // EMPTY SPACE AREA
          Expanded(
            child: Container(
              color: Color(0xFFEDEDED),
            ),
          ),
        ],
      ),
    );
  }
}