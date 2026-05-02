import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class BasicDetailsPage extends StatefulWidget {
  @override
  _BasicDetailsPageState createState() => _BasicDetailsPageState();
}

class _BasicDetailsPageState extends State<BasicDetailsPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? phoneNumber;
  bool showGstin = true;

  File? signatureImage;
  String? uploadedImageUrl;

  final picker = ImagePicker();

  // Controllers
  final businessName = TextEditingController();
  final gstin = TextEditingController();
  final phone1 = TextEditingController();
  final phone2 = TextEditingController();
  final email = TextEditingController();
  final address = TextEditingController();
  final pincode = TextEditingController();
  final description = TextEditingController();

  Map<String, dynamic> originalData = {};

  @override
  void initState() {
    super.initState();
    initData();
  }

  /// INIT
  Future<void> initData() async {
    final user = _auth.currentUser;
    if (user != null) {
      phoneNumber = user.phoneNumber;
      phone1.text = phoneNumber ?? "";
      await fetchData();
    }
  }

  /// FETCH
  Future<void> fetchData() async {
    if (phoneNumber == null) return;

    final doc =
    await _firestore.collection("users").doc(phoneNumber).get();

    if (doc.exists) {
      final data = doc.data()!;

      originalData = data;

      businessName.text = data["businessName"] ?? "";
      gstin.text = data["gstin"] ?? "";
      phone2.text = data["phone2"] ?? "";
      email.text = data["email"] ?? "";
      address.text = data["address"] ?? "";
      pincode.text = data["pincode"] ?? "";
      description.text = data["description"] ?? "";
      showGstin = data["showGstin"] ?? true;
      uploadedImageUrl = data["signatureUrl"];

      setState(() {});
    }
  }

  /// IMAGE PICK
  Future<void> pickImage() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        signatureImage = File(picked.path);
      });
    }
  }

  /// UPLOAD
  Future<void> uploadToImgbb() async {
    if (signatureImage == null) return;

    final bytes = await signatureImage!.readAsBytes();
    String base64Image = base64Encode(bytes);

    final response = await http.post(
      Uri.parse("https://api.imgbb.com/1/upload"),
      body: {
        "key": "53fe1494d631980c5df2ba325b2af11c",
        "image": base64Image,
      },
    );

    final data = jsonDecode(response.body);

    if (data["success"]) {
      uploadedImageUrl = data["data"]["url"];
    }
  }

  /// SAVE
  Future<void> saveData() async {
    if (phoneNumber == null) return;

    await uploadToImgbb();

    await _firestore.collection("users").doc(phoneNumber).set({
      "businessName": businessName.text,
      "gstin": gstin.text,
      "showGstin": showGstin,
      "phone1": phone1.text,
      "phone2": phone2.text,
      "email": email.text,
      "address": address.text,
      "pincode": pincode.text,
      "description": description.text,
      "signatureUrl": uploadedImageUrl ?? "",
      "updatedAt": DateTime.now(),
    }, SetOptions(merge: true));

    await fetchData();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Saved Successfully")),
    );
  }

  /// CANCEL
  void cancelEdit() {
    businessName.text = originalData["businessName"] ?? "";
    gstin.text = originalData["gstin"] ?? "";
    phone2.text = originalData["phone2"] ?? "";
    email.text = originalData["email"] ?? "";
    address.text = originalData["address"] ?? "";
    pincode.text = originalData["pincode"] ?? "";
    description.text = originalData["description"] ?? "";
    showGstin = originalData["showGstin"] ?? true;

    setState(() {});
  }

  /// 🔥 UPDATED TEXTFIELD (MATCH UI)
  Widget buildTextField(
      String hint,
      TextEditingController controller, {
        int maxLines = 1,
        bool enabled = true,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        enabled: enabled,
        decoration: InputDecoration(
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.grey),
            borderRadius: BorderRadius.circular(6),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.blue, width: 2),
            borderRadius: BorderRadius.circular(6),
          ),
          disabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade400),
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ),
    );
  }

  /// SIGNATURE UI
  Widget signatureBox() {
    return GestureDetector(
      onTap: pickImage,
      child: Container(
        width: double.infinity,
        height: 110,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.blue),
          borderRadius: BorderRadius.circular(6),
        ),
        child: signatureImage != null
            ? ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Image.file(signatureImage!, fit: BoxFit.cover),
        )
            : uploadedImageUrl != null
            ? ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Image.network(uploadedImageUrl!, fit: BoxFit.cover),
        )
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.upload, color: Colors.blue),
            SizedBox(height: 8),
            Text("Tap to upload signature"),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(12),
      child: SingleChildScrollView(
        child: Column(
          children: [
            buildTextField("Business Name", businessName),

            Row(
              children: [
                Expanded(child: buildTextField("GSTIN", gstin)),
                SizedBox(width: 10),
                Column(
                  children: [
                    Text("Show GST"),
                    Switch(
                      value: showGstin,
                      onChanged: (val) {
                        setState(() => showGstin = val);
                      },
                    ),
                  ],
                )
              ],
            ),

            buildTextField("Phone 1", phone1, enabled: false),
            buildTextField("Phone 2", phone2),
            buildTextField("Email", email),
            buildTextField("Address", address),
            buildTextField("Pincode", pincode),
            buildTextField("Description", description, maxLines: 3),

            SizedBox(height: 20),

            signatureBox(),

            SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: cancelEdit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey,
                    ),
                    child: Text("Cancel"),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: saveData,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                    ),
                    child: Text("Save"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}