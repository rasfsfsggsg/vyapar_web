import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class BusinessDetailsPage extends StatefulWidget {
  const BusinessDetailsPage({super.key});

  @override
  State<BusinessDetailsPage> createState() => _BusinessDetailsPageState();
}

class _BusinessDetailsPageState extends State<BusinessDetailsPage> {

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? phoneNumber;

  String? selectedState;
  String? selectedType;
  String? selectedCategory;

  bool showState = true;
  bool showType = true;
  bool showCategory = true;

  final address = TextEditingController();
  final gst = TextEditingController();

  File? signatureImage;
  String? uploadedUrl;

  final picker = ImagePicker();

  Map<String, dynamic> originalData = {};

  List<String> states = ["Delhi", "UP", "MP", "Rajasthan", "Gujarat"];
  List<String> types = ["Retail", "Wholesale", "Service", "Online", "Other"];
  List<String> categories = ["Food", "Clothing", "Electronics", "Medical", "Other"];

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
      await fetchData();
    }
  }

  /// FETCH
  Future<void> fetchData() async {
    if (phoneNumber == null) return;

    final doc = await _firestore.collection("users").doc(phoneNumber).get();

    if (doc.exists) {
      final data = doc.data()!;

      originalData = data;

      address.text = data["address"] ?? "";
      gst.text = data["gst"] ?? "";

      selectedState = data["state"];
      selectedType = data["businessType"];
      selectedCategory = data["category"];

      showState = data["showState"] ?? true;
      showType = data["showType"] ?? true;
      showCategory = data["showCategory"] ?? true;

      uploadedUrl = data["signatureUrl"];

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
  Future<void> uploadImage() async {
    if (signatureImage == null) return;

    final bytes = await signatureImage!.readAsBytes();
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
      uploadedUrl = data["data"]["url"];
    }
  }

  /// SAVE
  Future<void> saveData() async {
    if (phoneNumber == null) return;

    await uploadImage();

    await _firestore.collection("users").doc(phoneNumber).set({
      "address": address.text,
      "gst": gst.text,
      "state": selectedState ?? "",
      "businessType": selectedType ?? "",
      "category": selectedCategory ?? "",
      "showState": showState,
      "showType": showType,
      "showCategory": showCategory,
      "signatureUrl": uploadedUrl ?? "",
      "updatedAt": DateTime.now(),
    }, SetOptions(merge: true));

    await fetchData();

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text("Saved Successfully")));
  }

  /// CANCEL
  void cancelEdit() {
    address.text = originalData["address"] ?? "";
    gst.text = originalData["gst"] ?? "";

    selectedState = originalData["state"];
    selectedType = originalData["businessType"];
    selectedCategory = originalData["category"];

    showState = originalData["showState"] ?? true;
    showType = originalData["showType"] ?? true;
    showCategory = originalData["showCategory"] ?? true;

    uploadedUrl = originalData["signatureUrl"];

    setState(() {});
  }

  /// 🔥 TEXTFIELD UPDATED
  Widget buildField(String hint, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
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
        ),
      ),
    );
  }

  /// 🔥 DROPDOWN UPDATED
  Widget buildDropdown(
      String hint,
      List<String> items,
      String? value,
      Function(String?) onChanged,
      bool showToggle,
      Function(bool) onToggle
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          DropdownButtonFormField<String>(
            value: items.contains(value) ? value : null,
            hint: Text(hint),
            items: items.map((e) {
              return DropdownMenuItem(value: e, child: Text(e));
            }).toList(),
            onChanged: onChanged,
            decoration: InputDecoration(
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
            ),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const Text("Show on card", style: TextStyle(fontSize: 12)),
              Switch(value: showToggle, onChanged: onToggle)
            ],
          )
        ],
      ),
    );
  }

  /// 🔥 SIGNATURE UPDATED
  Widget signatureBox() {
    return GestureDetector(
      onTap: pickImage,
      child: Container(
        width: double.infinity,
        height: 120,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.blue),
          borderRadius: BorderRadius.circular(6),
        ),
        child: signatureImage != null
            ? ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Image.file(signatureImage!, fit: BoxFit.cover),
        )
            : uploadedUrl != null
            ? ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Image.network(uploadedUrl!, fit: BoxFit.cover),
        )
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.upload, color: Colors.blue),
            SizedBox(height: 6),
            Text("Upload Signature"),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: SingleChildScrollView(
        child: Column(
          children: [

            buildField("Business Address", address),
            buildField("GST Number", gst),

            buildDropdown(
                "State",
                states,
                selectedState,
                    (val) => setState(() => selectedState = val),
                showState,
                    (val) => setState(() => showState = val)
            ),

            buildDropdown(
                "Business Type",
                types,
                selectedType,
                    (val) => setState(() => selectedType = val),
                showType,
                    (val) => setState(() => showType = val)
            ),

            buildDropdown(
                "Business Category",
                categories,
                selectedCategory,
                    (val) => setState(() => selectedCategory = val),
                showCategory,
                    (val) => setState(() => showCategory = val)
            ),

            const SizedBox(height: 10),

            signatureBox(),

            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: cancelEdit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey,
                    ),
                    child: const Text("Cancel"),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: saveData,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                    ),
                    child: const Text("Save"),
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