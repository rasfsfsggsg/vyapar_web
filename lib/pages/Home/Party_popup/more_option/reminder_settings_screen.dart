import 'package:flutter/material.dart';

class ReminderSettingsScreen extends StatefulWidget {
  const ReminderSettingsScreen({super.key});

  @override
  State<ReminderSettingsScreen> createState() => _ReminderSettingsScreenState();
}

class _ReminderSettingsScreenState extends State<ReminderSettingsScreen> {
  bool selfReminder = true;
  int days = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFD7E3EC),
        elevation: 0,
        leading: const Icon(Icons.arrow_back, color: Colors.black),
        title: const Text(
          "Payment Reminder",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Icon(Icons.search, color: Colors.black),
          )
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Self Reminder Toggle Row
          Container(
            color: const Color(0xFFF2F2F2),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                const Expanded(
                  child: Row(
                    children: [
                      Text("Self Payment Reminder"),
                      SizedBox(width: 6),
                      Icon(Icons.info_outline, size: 16, color: Colors.grey),
                    ],
                  ),
                ),
                Switch(
                  value: selfReminder,
                  activeColor: Colors.blue,
                  onChanged: (val) {
                    setState(() {
                      selfReminder = val;
                    });
                  },
                )
              ],
            ),
          ),

          const Divider(height: 1),

          // Days Selector
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    "Remind me for payment due more than",
                    maxLines: 2,
                  ),
                ),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        if (days > 1) {
                          setState(() => days--);
                        }
                      },
                      child: const Text("-", style: TextStyle(fontSize: 18)),
                    ),
                    const SizedBox(width: 10),
                    Text("$days"),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () {
                        setState(() => days++);
                      },
                      child: const Text("+", style: TextStyle(fontSize: 18)),
                    ),
                  ],
                )
              ],
            ),
          ),

          const Divider(height: 1),

          // Frequency Row
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: const [
                Expanded(
                  child: Text("Self Payment Reminder"),
                ),
                Text("Once a Day", style: TextStyle(color: Colors.grey)),
                SizedBox(width: 6),
                Icon(Icons.arrow_drop_down, color: Colors.grey),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Section Header
          Container(
            width: double.infinity,
            color: const Color(0xFFD7E3EC),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: const Text(
              "Payment Reminder For party",
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ),

          const Divider(height: 1),

          // Reminder Message Row
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: const [
                Expanded(
                  child: Row(
                    children: [
                      Text("Reminder message to party"),
                      SizedBox(width: 6),
                      Icon(Icons.info_outline, size: 16, color: Colors.grey),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: Colors.grey),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
