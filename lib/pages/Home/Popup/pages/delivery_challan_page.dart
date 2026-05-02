import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:share_plus/share_plus.dart';

import '../../Report/Txn_Settings.dart';
import '../../item/Add_Item_Page.dart';
import '../Option/bank/add_bank_account_page.dart';
import 'Party/Add_Party.dart';
import 'package:http/http.dart' as http;

import 'image/invoice_utils.dart';
import 'image/invoice_utils3.dart';


class DeliveryChallanPage extends StatefulWidget {
  final Map<String, dynamic>? saleData; // 🔥 incoming data

  const DeliveryChallanPage({super.key, this.saleData});

  @override
  _DeliveryChallanPageState createState() => _DeliveryChallanPageState();
}
class _DeliveryChallanPageState extends State<DeliveryChallanPage> {
  TextEditingController customerController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController invoiceNoController = TextEditingController();
  List<Map<String, dynamic>> billedItems = [];
  bool get isEditMode => widget.saleData != null && widget.saleData!["id"] != null;
  DateTime? dueDate;




  DateTime selectedDate = DateTime.now();
  int receiptNo = 1;
  String uploadedImageUrl = "";

  String selectedPrefix = "None";
  List<String> prefixes = ["None"];
  TextEditingController amountController = TextEditingController();
  TextEditingController noteController = TextEditingController();

  double totalAmount = 0;




  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Map<String, dynamic>> partyList = [];

  /// 📅 DATE PICKER
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }



  Future<void> deleteSaleReturn() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      // 🔥 Agar edit mode me ho aur ID hai to delete karo
      if (widget.saleData != null && widget.saleData!["id"] != null) {
        await _firestore
            .collection("users")
            .doc(user.uid)
            .collection("delivery_challan")
            .doc(widget.saleData!["id"])
            .delete();
      }

      // 🔥 UI CLEAR
      clearAllFields();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Deleted Successfully")),
      );
    } catch (e) {
      print("Delete Error: $e");
    }
  }

  void clearAllFields() {
    setState(() {
      customerController.clear();
      phoneController.clear();
      noteController.clear();
      amountController.clear();

      billedItems.clear();

      totalAmount = 0;
      dueDate = null;

      uploadedImageUrl = "";

      selectedDate = DateTime.now();

      receiptNo = 1;
      selectedPrefix = "None";
    });
  }


  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: dueDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        dueDate = picked;
      });
    }
  }
  @override
  void initState() {
    super.initState();

    if (widget.saleData != null) {
      final data = widget.saleData!;

      customerController.text = data["customerName"] ?? "";
      phoneController.text = data["phone"] ?? "";
      invoiceNoController.text = data["invoiceNo"] ?? "";


      totalAmount = (data["totalAmount"] ?? 0).toDouble();

      amountController.text = totalAmount.toString();

      noteController.text = data["note"] ?? "";
      uploadedImageUrl = data["image"] ?? "";

      receiptNo = data["receiptNo"] ?? 1;
      selectedPrefix = data["prefix"] ?? "None";

      /// DATE
      if (data["date"] != null) {
        try {
          selectedDate = DateTime.parse(data["date"]);
        } catch (e) {}
      }

      if (data["dueDate"] != null) {
        try {
          dueDate = DateTime.parse(data["dueDate"]);
        } catch (e) {}
      }

      /// ITEMS
      if (data["items"] != null) {
        billedItems = List<Map<String, dynamic>>.from(data["items"]);
      }
    }
  }

  /// 🔥 FETCH PARTIES FROM FIRESTORE
  Future<void> fetchParties() async {
    final user = _auth.currentUser;
    if (user == null) return;

    var snapshot = await _firestore
        .collection("users")
        .doc(user.phoneNumber)
        .collection("parties")
        .get();

    setState(() {
      partyList = snapshot.docs.map((doc) => doc.data()).toList();
    });
  }



  Future<void> pickAndUploadImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile == null) return;

    File imageFile = File(pickedFile.path);

    var request = http.MultipartRequest(
      'POST',
      Uri.parse('https://api.imgbb.com/1/upload?key=94f2ae235069cdb13b1519d42c322c3a'),
    );

    request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));

    var response = await request.send();
    var res = await http.Response.fromStream(response);

    var data = jsonDecode(res.body);

    setState(() {
      uploadedImageUrl = data["data"]["url"];
    });
  }

  /// 🔥 CUSTOMER POPUP
  void openCustomerPopup() async {
    await fetchParties();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        TextEditingController searchController = TextEditingController();
        List<Map<String, dynamic>> filteredList = List.from(partyList);

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              height: MediaQuery
                  .of(context)
                  .size
                  .height * 0.75,
              padding: EdgeInsets.all(12),
              child: Column(
                children: [

                  /// SEARCH
                  TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      hintText: "Search Party",
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (val) {
                      setModalState(() {
                        filteredList = partyList.where((party) {
                          return party["name"]
                              .toLowerCase()
                              .contains(val.toLowerCase());
                        }).toList();
                      });
                    },
                  ),

                  SizedBox(height: 10),

                  /// ADD NEW PARTY (TOP)
                  ListTile(
                    leading: Icon(Icons.add, color: Colors.blue),
                    title: Text("Add New Party"),
                    onTap: () async {
                      final newParty = await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => AddPartyPage()),
                      );

                      if (newParty != null) {
                        fetchParties();
                      }
                    },
                  ),

                  Divider(),

                  /// LIST
                  Expanded(
                    child: ListView.builder(
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        var party = filteredList[index];

                        return ListTile(
                          title: Text(party["name"] ?? ""),
                          subtitle: Text(party["phone"] ?? ""),
                          onTap: () {
                            setState(() {
                              customerController.text = party["name"];
                              phoneController.text = party["phone"];
                            });
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<Map<String, dynamic>> getCompanyData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return {};

    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(user.phoneNumber) // ⚠️ IMPORTANT (tum phoneNumber use kar rahe ho)
        .get();

    return doc.data() ?? {};
  }

  /// 🔥 PREFIX POPUP (UPDATED)
  void _openReceiptPopup() {
    TextEditingController prefixController = TextEditingController();
    int tempReceiptNo = receiptNo;
    String tempPrefix = selectedPrefix;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  /// TITLE
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Receipt Settings",
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      IconButton(
                        icon: Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      )
                    ],
                  ),

                  SizedBox(height: 10),

                  /// PREFIX LIST
                  Wrap(
                    spacing: 8,
                    children: prefixes.map((prefix) {
                      return Chip(
                        label: Text(prefix),
                        backgroundColor: tempPrefix == prefix
                            ? Colors.blue
                            : Colors.grey.shade200,
                        labelStyle: TextStyle(
                            color: tempPrefix == prefix
                                ? Colors.white
                                : Colors.black),
                        deleteIcon: prefix == "None"
                            ? null
                            : Icon(Icons.close, size: 18),
                        onDeleted: prefix == "None"
                            ? null
                            : () {
                          setModalState(() {
                            prefixes.remove(prefix);
                            if (tempPrefix == prefix) {
                              tempPrefix = "None";
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),

                  SizedBox(height: 10),

                  /// ADD PREFIX
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: prefixController,
                          decoration: InputDecoration(
                            hintText: "Add Prefix",
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: () {
                          if (prefixController.text.isNotEmpty) {
                            setModalState(() {
                              prefixes.add(prefixController.text);
                              tempPrefix = prefixController.text;
                            });
                          }
                        },
                        child: Text("Add"),
                      )
                    ],
                  ),

                  SizedBox(height: 20),

                  /// RECEIPT NO
                  TextField(
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: "Challan No.",
                      border: OutlineInputBorder(),
                    ),
                    controller: TextEditingController(
                        text: tempReceiptNo.toString()),
                    onChanged: (val) {
                      tempReceiptNo = int.tryParse(val) ?? 1;
                    },
                  ),

                  SizedBox(height: 20),

                  /// SAVE
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          receiptNo = tempReceiptNo;
                          selectedPrefix = tempPrefix;
                        });
                        Navigator.pop(context);
                      },
                      child: Text("SAVE"),
                    ),
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> savePayment() async {
    final user = _auth.currentUser;
    if (user == null) return;

    String receiptId = "$selectedPrefix-$receiptNo";

    await _firestore
        .collection("users")
        .doc(user.uid)
        .collection("delivery_challan")
        .doc(receiptId)
        .set({
      "receiptNo": receiptNo,
      "prefix": selectedPrefix,
      "date": selectedDate.toIso8601String(),
      "customerName": customerController.text,
      "phone": phoneController.text,
      "totalAmount": totalAmount,

      "note": noteController.text,
      "image": uploadedImageUrl,
      /// 🔥 ADD THIS
      "type": "delivery_challan",
      "userId": user.uid,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }



  Future<int> getNextReceiptNo() async {
    final user = _auth.currentUser;
    if (user == null) return 1;

    DocumentReference ref = _firestore
        .collection("users")
        .doc(user.uid)
        .collection("counters")
        .doc("delivery_challan");

    return _firestore.runTransaction((transaction) async {
      DocumentSnapshot snap = await transaction.get(ref);

      int newNo = 1;

      if (snap.exists) {
        int current = snap["currentReceiptNo"] ?? 0;
        newNo = current + 1;

        transaction.update(ref, {
          "currentReceiptNo": newNo,
        });
      } else {
        transaction.set(ref, {
          "currentReceiptNo": 1,
        });
        newNo = 1;
      }

      return newNo;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text("Delivery Challan"),
          backgroundColor: Colors.blue,
          actions: [
            IconButton(
              icon: Icon(Icons.settings),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TxnSettingsPage(),
                  ),
                );
              },
            )
          ],
        ),

        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                /// RECEIPT + DATE
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [

                      Expanded(
                        child: GestureDetector(
                          onTap: _openReceiptPopup,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Challan No.", style: TextStyle(
                                  fontSize: 12, color: Colors.grey)),
                              Row(
                                children: [
                                  Text("$receiptNo"),
                                  Icon(Icons.keyboard_arrow_down, size: 16)
                                ],
                              )
                            ],
                          ),
                        ),
                      ),

                      Container(height: 30, width: 1, color: Colors.grey),

                      Expanded(
                        child: GestureDetector(
                          onTap: _pickDate,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text("Date", style: TextStyle(
                                  fontSize: 12, color: Colors.grey)),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(DateFormat('dd/MM/yyyy').format(
                                      selectedDate)),
                                  Icon(Icons.keyboard_arrow_down, size: 16)
                                ],
                              )
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 15),

                /// CUSTOMER
                TextField(
                  controller: customerController,
                  readOnly: true,
                  onTap: openCustomerPopup,
                  decoration: InputDecoration(
                    labelText: "Customer Name *",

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

                SizedBox(height: 12),

                /// PHONE
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: "Phone Number",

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

                SizedBox(height: 12),

                GestureDetector(
                  onTap: _pickDueDate,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          dueDate == null
                              ? "Select Due Date"
                              : DateFormat('dd/MM/yyyy').format(dueDate!),
                          style: TextStyle(
                            color: dueDate == null ? Colors.grey : Colors.black,
                          ),
                        ),
                        Icon(Icons.calendar_today, size: 18),
                      ],
                    ),
                  ),
                ),
                /// INVOICE DATE + INV NO


                SizedBox(height: 15),

                /// ADD ITEMS BUTTON
                GestureDetector(
                  onTap: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddItemPage1(),
                      ),
                    );

                    // Agar waha se items return kar rahe ho
                    if (result != null) {
                      setState(() {
                        billedItems.add(result);

                        /// 🔥 TOTAL CALCULATION
                        totalAmount = billedItems.fold(0, (sum, item) {
                          double price = (item["salePrice"] ?? 0).toDouble();
                          double qty = (item["qty"] ?? 1).toDouble();
                          double discount = (item["discount"] ?? 0).toDouble();
                          double subtotal = price * qty;
                          double finalAmount = subtotal - discount;

                          return sum + finalAmount;
                        });


                        /// 🔥 amount field auto fill
                        amountController.text = totalAmount.toStringAsFixed(2);
                      });
                    }
                  },


                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(6),
                      color: Colors.white,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add, color: Colors.blue),
                        SizedBox(width: 5),
                        Text(
                          "Add Items ",
                          style: TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          "(Optional)",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),

                if (billedItems.isNotEmpty)
                  Container(
                    margin: EdgeInsets.only(top: 10),
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        /// HEADER
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Billed Items",
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            Text("Rate excl. tax",
                                style: TextStyle(color: Colors.grey)),
                          ],
                        ),

                        SizedBox(height: 10),

                        /// ITEMS
                        ...billedItems.map((item) {
                          double price = (item["salePrice"] ?? 0).toDouble();
                          double qty = (item["qty"] ?? 1).toDouble();
                          double discount = (item["discount"] ?? 0).toDouble();


                          double subtotal = price * qty;
                          double finalAmount = subtotal - discount;

                          return Container(
                            margin: EdgeInsets.only(bottom: 10),
                            padding: EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [

                                /// NAME + PRICE
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(item["itemName"]),
                                    Text("₹ ${finalAmount.toStringAsFixed(2)}"),
                                  ],
                                ),

                                SizedBox(height: 5),

                                Text("Item Subtotal: $qty x $price = ₹ ${subtotal.toStringAsFixed(2)}"),

                                Text(
                                  "Discount: ₹ ${discount.toStringAsFixed(2)}",
                                  style: TextStyle(color: Colors.orange),
                                ),

                                Text("Tax: ₹ 0"),
                              ],
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),



                SizedBox(height: 15),

                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Column(
                    children: [

                      /// TOTAL AMOUNT
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Total Amount",
                              style: TextStyle(color: Colors.black87)),

                          Row(
                            children: [
                              Text("₹ "),
                              Container(
                                width: 100,
                                child: TextField(
                                  controller: amountController,
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.end,
                                  decoration: InputDecoration(
                                    isDense: true,
                                    border: UnderlineInputBorder(),
                                  ),
                                  onChanged: (val) {
                                    setState(() {
                                      totalAmount = double.tryParse(val) ?? 0;
                                    });
                                  },
                                ),
                              ),
                            ],
                          )
                        ],
                      ),

                      SizedBox(height: 10),



                      SizedBox(height: 10),

                      /// BALANCE DUE

                    ],
                  ),
                ),

                SizedBox(height: 20),

                /// PAYMENT TYPE (ICON + CLICKABLE)


                /// ADD PAYMENT TYPE (same dropdown)


                SizedBox(height: 10),






                Row(
                  children: [

                    /// NOTE BOX
                    Expanded(
                      child: Container(
                        height: 80, // ✅ same height as image
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.blue), // ✅ blue border
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: TextField(
                          controller: noteController,
                          maxLines: null,
                          expands: true, // ✅ full height fill karega
                          decoration: InputDecoration(
                            hintText: "Add Note",
                            border: InputBorder.none, // ❌ default border remove
                            contentPadding: EdgeInsets.all(10),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: 10),

                    /// IMAGE BOX
                    GestureDetector(
                      onTap: pickAndUploadImage,
                      child: Container(
                        height: 80,
                        width: 80,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.blue), // ✅ blue border
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: uploadedImageUrl.isEmpty
                              ? Icon(Icons.image, color: Colors.grey)
                              : Image.network(
                            uploadedImageUrl,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 160),

                /// BUTTONS
                /// 🔥 UPDATED BOTTOM BUTTONS (MATCH IMAGE UI)
                Row(
                  children: [

                    /// DELETE BUTTON
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          await deleteSaleReturn();
                        },
                        child: Container(
                          height: 50,
                          color: Colors.red.shade100,
                          child: Center(
                            child: Text(
                              "Delete",
                              style: TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    /// SAVE & NEW
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          if (customerController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Customer select karo")),
                            );
                            return;
                          }

                          final user = _auth.currentUser;
                          if (user == null) return;

                          int newReceiptNo = await getNextReceiptNo();

                          await _firestore
                              .collection("users")
                              .doc(user.uid)
                              .collection("delivery_challan")
                              .add({
                            "receiptNo": newReceiptNo,

                            "dueDate": dueDate?.toIso8601String(), // ✅ ADD THIS

                            "prefix": selectedPrefix,
                            "date": selectedDate.toIso8601String(),
                            "customerName": customerController.text,
                            "phone": phoneController.text,
                            "items": billedItems.map((item) => {
                              "itemName": item["itemName"] ?? "",
                              "salePrice": item["salePrice"] ?? 0,
                              "qty": item["qty"] ?? 1,
                              "discount": item["discount"] ?? 0,
                            }).toList(),
                            "totalAmount": totalAmount,

                            "note": noteController.text,
                            "image": uploadedImageUrl,
                            "type": "delivery_challan",
                            "createdAt": FieldValue.serverTimestamp(),
                          });

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Saved Successfully")),
                          );

                          /// 🔥 CLEAR FORM AFTER SAVE
                          clearAllFields();
                        },
                        child: Container(
                          height: 50,
                          color: Colors.grey.shade200,
                          child: Center(
                            child: Text(
                              "Save & New",
                              style: TextStyle(
                                color: Colors.black87,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    /// SAVE BUTTON
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          if (customerController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Customer select karo")),
                            );
                            return;
                          }

                          final user = _auth.currentUser;
                          if (user == null) return;

                          try {
                            if (isEditMode) {
                              /// 🔥 UPDATE EXISTING
                              await _firestore
                                  .collection("users")
                                  .doc(user.uid)
                                  .collection("delivery_challan")
                                  .doc(widget.saleData!["id"])
                                  .update({
                                "receiptNo": receiptNo,
                                "prefix": selectedPrefix,
                                "date": selectedDate.toIso8601String(),
                                "dueDate": dueDate?.toIso8601String(),
                                "customerName": customerController.text,
                                "phone": phoneController.text,
                                "items": billedItems.map((item) => {
                                  "itemName": item["itemName"] ?? "",
                                  "salePrice": item["salePrice"] ?? 0,
                                  "qty": item["qty"] ?? 1,
                                  "discount": item["discount"] ?? 0,
                                }).toList(),
                                "totalAmount": totalAmount,

                                "note": noteController.text,
                                "image": uploadedImageUrl,
                                "updatedAt": FieldValue.serverTimestamp(),
                              });

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Updated Successfully")),
                              );
                            } else {
                              /// 🔥 NEW SAVE
                              int newReceiptNo = await getNextReceiptNo();

                              await _firestore
                                  .collection("users")
                                  .doc(user.uid)
                                  .collection("delivery_challan")
                                  .add({
                                "receiptNo": newReceiptNo,
                                "prefix": selectedPrefix,
                                "date": selectedDate.toIso8601String(),
                                "customerName": customerController.text,
                                "phone": phoneController.text,
                                "items": billedItems.map((item) => {
                                  "itemName": item["itemName"] ?? "",
                                  "salePrice": item["salePrice"] ?? 0,
                                  "qty": item["qty"] ?? 1,
                                  "discount": item["discount"] ?? 0,
                                }).toList(),
                                "totalAmount": totalAmount,
                                "dueDate": dueDate?.toIso8601String(),

                                "note": noteController.text,
                                "image": uploadedImageUrl,
                                "type": "delivery_challan",
                                "createdAt": FieldValue.serverTimestamp(),
                              });

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Saved Successfully")),
                              );
                            }
                          } catch (e) {
                            print("Save/Edit Error: $e");
                          }
                        },
                        child: Container(
                          height: 50,
                          color: Colors.blue,
                          child: Center(
                            child: Text(
                              isEditMode ? "Edit" : "Save",                              style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    /// MORE MENU (3 DOTS)
                    Container(
                      height: 50,
                      width: 50,
                      color: Colors.white,
                      child: PopupMenuButton<String>(
                        icon: Icon(Icons.more_vert),
                        onSelected: (value) async {
                          final company = await getCompanyData();


                          /// 🔥 COMMON DATA (ek hi jagah define)
                          final data = {
                            "customerName": customerController.text,
                            "phone": phoneController.text,
                            "receiptNo": receiptNo,
                            "date": selectedDate.toString(),
                            "items": billedItems,
                            "dueDate": dueDate?.toIso8601String(),
                            "totalAmount": totalAmount,
                            /// 🔥 NEW (company data)
                            "companyName": company["businessName"] ?? "",
                            "companyPhone": company["phone1"] ?? "",
                            "note": noteController.text,
                          };

                          /// 🖼️ SAVE AS IMAGE
                          if (value == "image") {
                            final file = await InvoiceUtils3.generateImage(data: data);

                            if (file != null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Image Saved")),
                              );
                            }
                          }

                          /// 📤 SHARE (WHATSAPP)
                          else if (value == "whatsapp") {
                            final file = await InvoiceUtils3.generateImage(data: data);

                            if (file != null) {
                              await InvoiceUtils3.shareFile(file);
                            }
                          }

                          /// 📄 SAVE AS PDF
                          else if (value == "pdf") {
                            final file = await InvoiceUtils3.generatePDF(data: data);

                            if (file != null) {
                              await InvoiceUtils3.shareFile(file);
                            }
                          }

                          /// ❌ DELETE
                          else if (value == "delete") {
                            await deleteSaleReturn();
                          }
                        },

                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: "whatsapp",
                            child: Text("Share on WhatsApp"),
                          ),
                          PopupMenuItem(
                            value: "pdf",
                            child: Text("Save as PDF"),
                          ),
                          PopupMenuItem(
                            value: "image",
                            child: Text("Save as Image"),
                          ),
                          PopupMenuItem(
                            value: "delete",
                            child: Text("Delete"),
                          ),
                        ],
                      ),
                    )
                  ],
                )
              ],
            ),
          ),
        )
    );
  }
}