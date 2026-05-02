import 'package:flutter/material.dart';

class SaleReportPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFE9F0F6),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: Icon(Icons.arrow_back, color: Colors.black),
        title: Text(
          "Sale Report",
          style: TextStyle(color: Colors.black),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Icon(Icons.picture_as_pdf, color: Colors.red),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Icon(Icons.insert_chart, color: Colors.blue),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Icon(Icons.grid_on, color: Colors.green),
          ),
        ],
      ),

      body: Column(
        children: [
          // 🔹 TOP FILTER BAR
          Container(
            color: Colors.white,
            padding: EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Column(
              children: [
                Row(
                  children: [
                    Text(
                      "This Month",
                      style: TextStyle(fontSize: 13),
                    ),
                    Icon(Icons.arrow_drop_down, size: 20),

                    SizedBox(width: 10),

                    Container(
                      height: 20,
                      width: 1,
                      color: Colors.grey.shade300,
                    ),

                    SizedBox(width: 10),

                    Icon(Icons.calendar_today,
                        size: 16, color: Colors.blue),

                    SizedBox(width: 6),

                    Text("01/04/2026",
                        style: TextStyle(fontSize: 13)),

                    SizedBox(width: 6),

                    Text("TO", style: TextStyle(fontSize: 13)),

                    SizedBox(width: 6),

                    Text("30/04/2026",
                        style: TextStyle(fontSize: 13)),
                  ],
                ),

                SizedBox(height: 12),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Filters Applied:",
                      style: TextStyle(fontSize: 13),
                    ),

                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border:
                        Border.all(color: Colors.grey.shade300),
                        color: Colors.white,
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.filter_list, size: 16),
                          SizedBox(width: 4),
                          Text(
                            "Filters",
                            style: TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    )
                  ],
                ),

                SizedBox(height: 10),

                // 🔹 Chips
                Row(
                  children: [
                    chip("Txns Type - Sale & Cr. Note"),
                    SizedBox(width: 8),
                    chip("Party - All Party"),
                  ],
                )
              ],
            ),
          ),

          // 🔹 EMPTY STATE
          Expanded(
            child: Container(
              width: double.infinity,
              color: Color(0xFFDCE7F1),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.description,
                      size: 90, color: Colors.blue.shade200),

                  SizedBox(height: 12),

                  Text(
                    "No Data Available",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),

                  SizedBox(height: 6),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      "No data is available for this report. Please try again after making relevant changes.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  // 🔹 Chip Widget (Exact Style)
  Widget chip(String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Color(0xFFF1F3F6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 12),
      ),
    );
  }
}