import 'package:flutter/material.dart';

class PartyStatementPage extends StatelessWidget {
  const PartyStatementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6EFF7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: const Icon(Icons.arrow_back, color: Colors.black),
        title: const Text(
          "Party Statement",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 6),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text("CA", style: TextStyle(color: Colors.white, fontSize: 10)),
          ),
          Container(
            margin: const EdgeInsets.only(right: 6),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text("Pdf", style: TextStyle(color: Colors.white)),
          ),
          Container(
            margin: const EdgeInsets.only(right: 10),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text("xls", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                const Text("This Month"),
                const Icon(Icons.arrow_drop_down),
                const SizedBox(width: 10),
                const Icon(Icons.calendar_today, size: 16, color: Colors.blue),
                const SizedBox(width: 6),
                const Text("01/04/2026"),
                const SizedBox(width: 6),
                const Text("TO"),
                const SizedBox(width: 6),
                const Text("30/04/2026"),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.filter_alt_outlined, size: 16, color: Colors.blue),
                      SizedBox(width: 4),
                      Text("Filters"),
                    ],
                  ),
                )
              ],
            ),
          ),

          // Filters Applied
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Text("Filters Applied:"),
          ),

          const SizedBox(height: 6),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text("Theme - Vyapar View"),
            ),
          ),

          const SizedBox(height: 10),

          // Select Party Dropdown
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 6,
                  )
                ],
              ),
              child: Row(
                children: const [
                  Expanded(child: Text("Select Party", style: TextStyle(color: Colors.grey))),
                  Icon(Icons.arrow_drop_down)
                ],
              ),
            ),
          ),

          const SizedBox(height: 40),

          // Empty State
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.description_outlined, size: 80, color: Colors.blueGrey),
                const SizedBox(height: 16),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    "To see the statement in full detail, please select a party.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
