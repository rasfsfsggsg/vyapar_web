import 'package:flutter/material.dart';

class PartySettingsPage extends StatefulWidget {
  const PartySettingsPage({super.key});

  @override
  State<PartySettingsPage> createState() => _PartySettingsPageState();
}

class _PartySettingsPageState extends State<PartySettingsPage> {
  bool gstin = true;
  bool grouping = false;
  bool shippingAddress = true;
  bool printShipping = true;
  bool invite = true;
  bool loyalty = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFD7E3EC),
        elevation: 0,
        leading: const Icon(Icons.arrow_back, color: Colors.black),
        title: const Text(
          "Party",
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
        children: [
          _tile(
            title: "GSTIN Number",
            value: gstin,
            onChanged: (v) => setState(() => gstin = v),
          ),
          const Divider(height: 1),

          _tile(
            title: "Party Grouping",
            value: grouping,
            onChanged: (v) => setState(() => grouping = v),
          ),
          const Divider(height: 1),

          _arrowTile("Party Additional Fields"),
          const Divider(height: 1),

          _tile(
            title: "Party Shipping Address",
            value: shippingAddress,
            onChanged: (v) => setState(() => shippingAddress = v),
          ),
          const Divider(height: 1),

          _tile(
            title: "Print Shipping Address",
            value: printShipping,
            onChanged: (v) => setState(() => printShipping = v),
          ),
          const Divider(height: 1),

          _tile(
            title: "Invite parties to add themselves",
            value: invite,
            onChanged: (v) => setState(() => invite = v),
          ),
          const Divider(height: 1),

          _loyaltyTile(),
          const Divider(height: 1),
        ],
      ),
    );
  }

  Widget _tile({required String title, required bool value, required Function(bool) onChanged}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Text(title),
                const SizedBox(width: 6),
                const Icon(Icons.info_outline, size: 16, color: Colors.grey),
              ],
            ),
          ),
          Switch(
            value: value,
            activeColor: Colors.blue,
            onChanged: onChanged,
          )
        ],
      ),
    );
  }

  Widget _arrowTile(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Text(title),
                const SizedBox(width: 6),
                const Icon(Icons.info_outline, size: 16, color: Colors.grey),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey)
        ],
      ),
    );
  }

  Widget _loyaltyTile() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                const Text("Loyalty Points"),
                const SizedBox(width: 6),
                const Icon(Icons.info_outline, size: 16, color: Colors.grey),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: Colors.purple,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.star, size: 12, color: Colors.white),
                )
              ],
            ),
          ),
          Switch(
            value: loyalty,
            activeColor: Colors.blue,
            onChanged: (v) => setState(() => loyalty = v),
          )
        ],
      ),
    );
  }
}
