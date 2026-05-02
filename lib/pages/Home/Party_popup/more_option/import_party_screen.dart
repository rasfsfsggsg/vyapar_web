import 'package:flutter/material.dart';

class ImportPartyScreen extends StatelessWidget {
  const ImportPartyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: const Icon(Icons.arrow_back, color: Colors.black),
        title: const Text(
          "Import Parties from Contacts",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Box
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            height: 45,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F1F1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: const [
                Icon(Icons.search, color: Colors.blue),
                SizedBox(width: 10),
                Text(
                  "Search Contact",
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),

          Container(
            height: 8,
            color: const Color(0xFFF5F5F5),
          ),

          // Section Title
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Text(
              "LISTED CONTACT",
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
                letterSpacing: 1,
              ),
            ),
          ),

          const Divider(height: 1),

          // Contact Item 1
          _contactItem(name: "Aabed", phone: "+918955760196"),

          const Divider(height: 1),

          // Contact Item 2
          _contactItem(name: "Aabeed", phone: "+918270060100"),

          const Divider(height: 1),
        ],
      ),
    );
  }

  static Widget _contactItem({required String name, required String phone}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          const Checkbox(value: false, onChanged: null),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 4),
              Text(
                phone,
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ],
          )
        ],
      ),
    );
  }
}
