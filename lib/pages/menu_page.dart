import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:share_plus/share_plus.dart';

import 'BusinessProfile/basic_details_page.dart';
import 'BusinessProfile/business_details_page.dart';

class BusinessProfilePage extends StatefulWidget {
  const BusinessProfilePage({super.key});

  @override
  State<BusinessProfilePage> createState() => _BusinessProfilePageState();
}

class _BusinessProfilePageState extends State<BusinessProfilePage> {

  int selectedTab = 0;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Map<String, dynamic>? userData;

  final picker = ImagePicker();

  List<String> backgrounds = [
    "https://i.ibb.co/7QpKsCX/bg1.jpg",
    "https://i.ibb.co/2kR5zqX/bg2.jpg",
    "https://i.ibb.co/Fz3Yt9W/bg3.jpg",
  ];

  int currentBgIndex = 0;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  /// ================= FETCH =================
  Future<void> fetchData() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final doc = await _firestore
        .collection("users")
        .doc(user.phoneNumber)
        .get();

    if (doc.exists) {
      setState(() {
        userData = doc.data();
      });
    }
  }

  /// ================= IMAGE UPLOAD =================
  Future<String?> uploadImage(File file) async {
    final bytes = await file.readAsBytes();
    String base64Image = base64Encode(bytes);

    final res = await http.post(
      Uri.parse("https://api.imgbb.com/1/upload"),
      body: {
        "key": "53fe1494d631980c5df2ba325b2af11c",
        "image": base64Image,
      },
    );

    final data = jsonDecode(res.body);

    if (data["success"]) {
      return data["data"]["url"];
    }
    return null;
  }

  /// ================= PICK LOGO =================
  Future<void> pickLogo() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      String? url = await uploadImage(File(picked.path));

      final user = _auth.currentUser;

      await _firestore.collection("users").doc(user!.phoneNumber).set({
        "signatureUrl": url
      }, SetOptions(merge: true));

      fetchData();
    }
  }

  /// ================= PICK BG =================
  Future<void> pickBackground() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      String? url = await uploadImage(File(picked.path));

      final user = _auth.currentUser;

      await _firestore.collection("users").doc(user!.phoneNumber).set({
        "bgImage": url
      }, SetOptions(merge: true));

      fetchData();
    }
  }

  /// ================= SAVE =================
  Future<void> saveCard() async {
    final user = _auth.currentUser;
    if (user == null || userData == null) return;

    await _firestore.collection("business_cards").doc(user.phoneNumber).set({
      "name": userData!["companyName"] ?? "My Company",
      "phone": userData!["phone1"] ?? "",
      "email": userData!["email"] ?? "",
      "address": userData!["address"] ?? "",
      "logoUrl": userData!["signatureUrl"] ?? "",
      "backgroundImage":
      userData!["bgImage"] ?? backgrounds[currentBgIndex],
      "createdAt": DateTime.now(),
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text("Card Saved")));
  }

  /// ================= SHARE =================
  void shareCard() {
    String text =
        "Check my business card:\n${userData?["companyName"] ?? "My Company"}\n${userData?["phone1"] ?? ""}";
    Share.share(text);
  }

  /// ================= MAIN UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,

      appBar: AppBar(

        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Business Profile",
                style: TextStyle(color: Colors.black)),
            Text("Manage your identity",
                style: TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
        actions: [
          _iconBtn(Icons.image, pickBackground, Colors.blue),
          _iconBtn(Icons.save, saveCard, Colors.green),
          _iconBtn(Icons.share, shareCard, Colors.orange),
        ],
      ),

      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFEEF4FF),
              Color(0xFFDCE8FF),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),

        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [

                /// 🔥 CARD
                GestureDetector(
                  onHorizontalDragEnd: (_) {
                    setState(() {
                      currentBgIndex =
                          (currentBgIndex + 1) % backgrounds.length;
                    });
                  },
                  child: _businessCard(),
                ),

                const SizedBox(height: 12),

                /// INFO STRIP
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.lightbulb, color: Colors.orange),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "Sharing digital cards increases business growth 🚀",
                          style: TextStyle(fontSize: 13),
                        ),
                      )
                    ],
                  ),
                ),

                const SizedBox(height: 15),

                /// TABS
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(child: _tab("Basic Details", 0)),
                      Expanded(child: _tab("Business Details", 1)),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: selectedTab == 0
                      ? BasicDetailsPage()
                      :  BusinessDetailsPage(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// ================= BUSINESS CARD =================
  Widget _businessCard() {
    if (userData == null) return const SizedBox();

    return Container(
      margin: const EdgeInsets.all(12),
      height: 190,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        image: DecorationImage(
          image: NetworkImage(
            userData!["bgImage"] ?? backgrounds[currentBgIndex],
          ),
          fit: BoxFit.cover,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: Colors.black.withOpacity(0.45),
        ),
        child: Row(
          children: [

            /// LEFT
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  Text(
                    userData!["companyName"] ?? "My Company",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  _infoRow(Icons.phone, userData!["phone1"]),
                  _infoRow(Icons.email, userData!["email"]),
                  _infoRow(Icons.location_on, userData!["address"]),
                ],
              ),
            ),

            /// LOGO
            GestureDetector(
              onTap: pickLogo,
              child: Container(
                height: 70,
                width: 70,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: userData!["signatureUrl"] != null
                    ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    userData!["signatureUrl"],
                    fit: BoxFit.cover,
                  ),
                )
                    : const Icon(Icons.camera_alt),
              ),
            )
          ],
        ),
      ),
    );
  }

  /// ================= SMALL WIDGETS =================
  Widget _infoRow(IconData icon, String? text) {
    if (text == null || text.isEmpty) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap, Color color) {
    return IconButton(
      icon: Icon(icon, color: color),
      onPressed: onTap,
    );
  }

  Widget _tab(String title, int index) {
    bool isSelected = selectedTab == index;

    return GestureDetector(
      onTap: () => setState(() => selectedTab = index),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.blue : Colors.grey,
                fontWeight:
                isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: 3,
            width: isSelected ? 60 : 0,
            color: Colors.blue,
          )
        ],
      ),
    );
  }
}