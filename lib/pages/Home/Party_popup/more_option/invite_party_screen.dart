import 'package:flutter/material.dart';

class InvitePartyScreen extends StatelessWidget {
  const InvitePartyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Invite Party")),
      body: const Center(child: Text("Invite Party Screen")),
    );
  }
}