import 'package:flutter/material.dart';

class PLHeader extends StatelessWidget {
  const PLHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(top: 40, left: 10, right: 10, bottom: 10),
      color: Colors.white,
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.arrow_back),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  "Profit And Loss Report",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              _iconBox("Pdf", Colors.red),
              SizedBox(width: 8),
              _iconBox("Xls", Colors.green),
            ],
          ),
          SizedBox(height: 10),
          Row(
            children: [
              Text("This Month"),
              Icon(Icons.arrow_drop_down),
              SizedBox(width: 10),
              Icon(Icons.calendar_today, size: 16),
              SizedBox(width: 5),
              Text("01/04/2026"),
              SizedBox(width: 5),
              Text("TO"),
              SizedBox(width: 5),
              Text("30/04/2026"),
            ],
          )
        ],
      ),
    );
  }

  Widget _iconBox(String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(text, style: TextStyle(color: Colors.white)),
    );
  }
}