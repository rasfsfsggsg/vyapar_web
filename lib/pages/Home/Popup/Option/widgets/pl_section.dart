import 'package:flutter/material.dart';

class PLItem {
  final String title;
  final bool positive;

  PLItem(this.title, this.positive);
}

class PLSection extends StatelessWidget {
  final String title;
  final List<PLItem> items;

  const PLSection({super.key, required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 10),
      color: Colors.white,
      child: Column(
        children: [
          _header(),
          ...items.map((e) => _row(e)).toList(),
        ],
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
              child: Text(title,
                  style: TextStyle(fontWeight: FontWeight.bold))),
          Text("Amount", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _row(PLItem item) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(item.title)),
          Text(
            "₹ 0.00",
            style: TextStyle(
              color: item.positive ? Colors.green : Colors.red,
            ),
          ),
        ],
      ),
    );
  }
}