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

import 'image/invoice_utils2.dart';



class SaleReturnPage extends StatefulWidget {
  final Map<String, dynamic>? saleData; // 🔥 incoming data

  const SaleReturnPage({super.key, this.saleData});

  @override
  _SaleReturnPageState createState() => _SaleReturnPageState();
}
class _SaleReturnPageState extends State<SaleReturnPage> {
  TextEditingController customerController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController invoiceNoController = TextEditingController();
  DateTime? invoiceDate;
  TextEditingController paidController = TextEditingController();
  List<Map<String, dynamic>> billedItems = [];
  bool get isEditMode => widget.saleData != null && widget.saleData!["id"] != null;

  double paidAmount = 0;
  double balanceDue = 0;


  DateTime selectedDate = DateTime.now();
  int receiptNo = 1;
  List<Map<String, dynamic>> bankAccounts = [];
  String selectedBank = "";
  String uploadedImageUrl = "";

  String selectedPrefix = "None";
  List<String> prefixes = ["None"];
  TextEditingController amountController = TextEditingController();
  TextEditingController noteController = TextEditingController();

  double totalAmount = 0;


  String selectedPaymentType = "Cash";

  List<Map<String, dynamic>> paymentTypes = [
    {"name": "Cash", "icon": Icons.money},
    {"name": "Cheque", "icon": Icons.receipt},
    {"name": "Bank", "icon": Icons.account_balance},
  ];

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

  Future<void> _pickInvoiceDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: invoiceDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() => invoiceDate = picked);
    }
  }

  List<Map<String, dynamic>> allItems = [];

  Future<void> fetchItems() async {
    final user = _auth.currentUser;
    if (user == null) return;

    var snapshot = await _firestore
        .collection("users")
        .doc(user.uid)
        .collection("items")
        .get();

    allItems = snapshot.docs.map((doc) => doc.data()).toList();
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
            .collection("sale_return")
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

  void openItemPopup() async {
    await fetchItems();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        TextEditingController searchController = TextEditingController();
        List<Map<String, dynamic>> filteredList = List.from(allItems);

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              padding: EdgeInsets.all(12),
              child: Column(
                children: [

                  /// 🔍 SEARCH BAR
                  TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      hintText: "Search Item",
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (val) {
                      setModalState(() {
                        filteredList = allItems.where((item) {
                          return item["itemName"]
                              .toLowerCase()
                              .contains(val.toLowerCase());
                        }).toList();
                      });
                    },
                  ),

                  SizedBox(height: 10),

                  /// ➕ FIXED ADD ITEM BUTTON
                  ListTile(
                    leading: Icon(Icons.add, color: Colors.blue),
                    title: Text("Add New Item"),
                    onTap: () async {
                      Navigator.pop(context); // 🔥 popup close

                      final newItem = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddItemPage1(),
                        ),
                      );

                      if (newItem != null) {
                        setState(() {
                          billedItems.add({
                            "itemName": newItem["itemName"] ?? "",
                            "salePrice": newItem["salePrice"] ?? 0,
                            "qty": newItem["qty"] ?? 1,
                            "discount": newItem["discount"] ?? 0,
                          });

                          _recalculateTotal();
                        });
                      }
                    },
                  ),
                  Divider(),

                  /// 📦 ITEM LIST
                  Expanded(
                    child: ListView.builder(
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        var item = filteredList[index];

                        return ListTile(
                          title: Text(item["itemName"] ?? ""),
                          subtitle: Text("₹ ${item["salePrice"] ?? 0}"),
                          onTap: () {
                            setState(() {
                              billedItems.add({
                                "itemName": item["itemName"],
                                "salePrice": item["salePrice"] ?? 0,
                                "qty": item["qty"] ?? 1,
                                "discount": item["discount"] ?? 0,
                              });

                              _recalculateTotal();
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

  void _recalculateTotal() {
    totalAmount = billedItems.fold(0, (sum, item) {
      double price = (item["salePrice"] ?? 0).toDouble();
      double qty = (item["qty"] ?? 1).toDouble();
      double discount = (item["discount"] ?? 0).toDouble();

      double subtotal = price * qty;
      double finalAmount = subtotal - discount;

      return sum + finalAmount;
    });

    balanceDue = totalAmount - paidAmount;
    amountController.text = totalAmount.toStringAsFixed(2);
  }



  void clearAllFields() {
    setState(() {
      customerController.clear();
      phoneController.clear();
      invoiceNoController.clear();
      paidController.clear();
      noteController.clear();
      amountController.clear();

      billedItems.clear();

      totalAmount = 0;
      paidAmount = 0;
      balanceDue = 0;

      selectedPaymentType = "Cash";
      selectedBank = "";
      uploadedImageUrl = "";

      invoiceDate = null;
      selectedDate = DateTime.now();

      receiptNo = 1;
      selectedPrefix = "None";
    });
  }

  @override
  void initState() {
    super.initState();

    if (widget.saleData != null) {
      final data = widget.saleData!;


      customerController.text = data["customerName"] ?? "";
      phoneController.text = data["phone"] ?? "";
      invoiceNoController.text = data["invoiceNo"] ?? "";

      selectedPaymentType = data["paymentType"] ?? "Cash";
      selectedBank = data["bankName"] ?? "";

      totalAmount = (data["totalAmount"] ?? 0).toDouble();
      paidAmount = (data["paidAmount"] ?? 0).toDouble();
      balanceDue = (data["balanceDue"] ?? 0).toDouble();

      amountController.text = totalAmount.toString();
      paidController.text = paidAmount.toString();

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

  Future<void> fetchBankAccounts() async {
    final user = _auth.currentUser;
    if (user == null) return;

    var snapshot = await _firestore
        .collection("bank_accounts")
        .where("userId", isEqualTo: user.uid)
        .get();

    setState(() {
      bankAccounts =
          snapshot.docs.map((doc) => doc.data()).toList();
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
                      labelText: "Receipt No",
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
        .collection("sale_return")
        .doc(receiptId)
        .set({
      "receiptNo": receiptNo,
      "prefix": selectedPrefix,
      "date": selectedDate.toIso8601String(),
      "invoiceNo": invoiceNoController.text,
      "invoiceDate": invoiceDate?.toIso8601String(),
      "customerName": customerController.text,
      "phone": phoneController.text,
      "totalAmount": totalAmount,
      "paidAmount": paidAmount,
      "balanceDue": balanceDue,
      "paymentType": selectedPaymentType,
      "bankName": selectedBank,
      "note": noteController.text,
      "image": uploadedImageUrl,
      /// 🔥 ADD THIS
      "type": "sale_return",
      "userId": user.uid,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  void openPaymentTypeDropdown() async {
    await fetchBankAccounts(); // 🔥 bank fetch first

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(12),
          height: MediaQuery.of(context).size.height * 0.6,
          child: Column(
            children: [

              /// TITLE
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Select Payment Type",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  )
                ],
              ),

              Divider(),

              /// CASH + CHEQUE
              ...paymentTypes.map((type) {
                return ListTile(
                  leading: Icon(type["icon"], color: Colors.green),
                  title: Text(type["name"]),
                  onTap: () {
                    setState(() {
                      selectedPaymentType = type["name"];
                    });
                    Navigator.pop(context);
                  },
                );
              }).toList(),

              /// BANK SECTION
              Divider(),
              Align(
                alignment: Alignment.centerLeft,
                child: Text("Bank Accounts",
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),

              /// BANK LIST
              Expanded(
                child: ListView(
                  children: [

                    /// BANKS FROM FIRESTORE
                    ...bankAccounts.map((bank) {
                      return ListTile(
                        leading: Icon(Icons.account_balance, color: Colors.green),
                        title: Text(bank["bankName"] ?? ""),
                        subtitle: Text(bank["accountNumber"] ?? ""),
                        trailing: selectedBank == bank["bankName"]
                            ? Icon(Icons.check, color: Colors.green)
                            : null,
                        onTap: () {
                          setState(() {
                            selectedPaymentType = "Bank";
                            selectedBank = bank["bankName"];
                          });
                          Navigator.pop(context);
                        },
                      );
                    }).toList(),

                    /// ➕ ADD BANK ACCOUNT
                    ListTile(
                      leading: Icon(Icons.add, color: Colors.blue),
                      title: Text("Add Bank Account"),
                      onTap: () async {
                        Navigator.pop(context);

                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AddBankAccountPage(),
                          ),
                        );

                        fetchBankAccounts();
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<int> getNextReceiptNo() async {
    final user = _auth.currentUser;
    if (user == null) return 1;

    DocumentReference ref = _firestore
        .collection("users")
        .doc(user.uid)
        .collection("counters")
        .doc("sale_return");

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
          title: Text("Add Sale Return"),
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
                              Text("Receipt No.", style: TextStyle(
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

                SizedBox(height: 15),

                /// INVOICE DATE + INV NO
                Row(
                  children: [

                    /// INVOICE DATE
                    Expanded(
                      child: GestureDetector(
                        onTap: _pickInvoiceDate,
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                invoiceDate == null
                                    ? "Invoice Date"
                                    : DateFormat('dd/MM/yyyy').format(invoiceDate!),
                                style: TextStyle(color: Colors.grey[700]),
                              ),
                              Icon(Icons.calendar_today, size: 18)
                            ],
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: 10),

                    /// INVOICE NO
                    Expanded(
                      child: TextField(
                        controller: invoiceNoController,
                        decoration: InputDecoration(
                          hintText: "Inv No.",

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
                    ),
                  ],
                ),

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

                        balanceDue = totalAmount - paidAmount;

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
                                      balanceDue = totalAmount - paidAmount;
                                    });
                                  },
                                ),
                              ),
                            ],
                          )
                        ],
                      ),

                      SizedBox(height: 10),

                      /// PAID INPUT
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Paid"),

                          Row(
                            children: [
                              Text("₹ "),
                              Container(
                                width: 100,
                                child: TextField(
                                  controller: paidController,
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.end,
                                  decoration: InputDecoration(
                                    isDense: true,
                                    border: UnderlineInputBorder(
                                      borderSide: BorderSide(
                                        style: BorderStyle.solid,
                                      ),
                                    ),
                                  ),
                                  onChanged: (val) {
                                    setState(() {
                                      paidAmount = double.tryParse(val) ?? 0;
                                      balanceDue = totalAmount - paidAmount;
                                    });
                                  },
                                ),
                              ),
                            ],
                          )
                        ],
                      ),

                      SizedBox(height: 10),

                      /// BALANCE DUE
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Balance Due",
                            style: TextStyle(color: Colors.green),
                          ),

                          Row(
                            children: [
                              Text("₹ "),
                              Text(
                                balanceDue.toStringAsFixed(2),
                                style: TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20),

                /// PAYMENT TYPE (ICON + CLICKABLE)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Payment Type"),
                    GestureDetector(
                      onTap: openPaymentTypeDropdown,
                      child: Row(
                        children: [
                          Icon(
                            paymentTypes.firstWhere((e) =>
                            e["name"] == selectedPaymentType)["icon"],
                            color: Colors.green,
                          ),
                          SizedBox(width: 5),
                          Text(selectedPaymentType),
                          Icon(Icons.arrow_drop_down),
                        ],
                      ),
                    ),
                  ],
                ),

                /// ADD PAYMENT TYPE (same dropdown)
                GestureDetector(
                  onTap: openPaymentTypeDropdown,
                  child: Text("+ Add Payment Type",
                      style: TextStyle(color: Colors.blue)),
                ),

                SizedBox(height: 10),

                if (selectedPaymentType == "Cheque")
                  TextField(
                    decoration: InputDecoration(
                      labelText: "Payment Ref No.",
                      hintText: "Reference No.",
                      border: UnderlineInputBorder(),
                    ),
                  ),


                SizedBox(height: 20),

                /// NOTE + IMAGE
                Text("Description", style: TextStyle(color: Colors.grey)),
                SizedBox(height: 5),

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

                SizedBox(height: 20),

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
                              .collection("sale_return")
                              .add({
                            "receiptNo": newReceiptNo,
                            "prefix": selectedPrefix,
                            "date": selectedDate.toIso8601String(),
                            "customerName": customerController.text,
                            "phone": phoneController.text,
                            "invoiceNo": invoiceNoController.text,
                            "invoiceDate": invoiceDate?.toIso8601String(),
                            "items": billedItems.map((item) => {
                              "itemName": item["itemName"] ?? "",
                              "salePrice": item["salePrice"] ?? 0,
                              "qty": item["qty"] ?? 1,
                              "discount": item["discount"] ?? 0,
                            }).toList(),
                            "totalAmount": totalAmount,
                            "paidAmount": paidAmount,
                            "balanceDue": balanceDue,
                            "paymentType": selectedPaymentType,
                            "bankName": selectedBank,
                            "note": noteController.text,
                            "image": uploadedImageUrl,
                            "type": "sale_return",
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
                                  .collection("sale_return")
                                  .doc(widget.saleData!["id"])
                                  .update({
                                "receiptNo": receiptNo,
                                "prefix": selectedPrefix,
                                "date": selectedDate.toIso8601String(),
                                "customerName": customerController.text,
                                "phone": phoneController.text,
                                "invoiceNo": invoiceNoController.text,
                                "invoiceDate": invoiceDate?.toIso8601String(),
                                "items": billedItems.map((item) => {
                                  "itemName": item["itemName"] ?? "",
                                  "salePrice": item["salePrice"] ?? 0,
                                  "qty": item["qty"] ?? 1,
                                  "discount": item["discount"] ?? 0,
                                }).toList(),
                                "totalAmount": totalAmount,
                                "paidAmount": paidAmount,
                                "balanceDue": balanceDue,
                                "paymentType": selectedPaymentType,
                                "bankName": selectedBank,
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
                                  .collection("sale_return")
                                  .add({
                                "receiptNo": newReceiptNo,
                                "prefix": selectedPrefix,
                                "date": selectedDate.toIso8601String(),
                                "customerName": customerController.text,
                                "phone": phoneController.text,
                                "invoiceNo": invoiceNoController.text,
                                "invoiceDate": invoiceDate?.toIso8601String(),
                                "items": billedItems.map((item) => {
                                  "itemName": item["itemName"] ?? "",
                                  "salePrice": item["salePrice"] ?? 0,
                                  "qty": item["qty"] ?? 1,
                                  "discount": item["discount"] ?? 0,
                                }).toList(),
                                "totalAmount": totalAmount,
                                "paidAmount": paidAmount,
                                "balanceDue": balanceDue,
                                "paymentType": selectedPaymentType,
                                "bankName": selectedBank,
                                "note": noteController.text,
                                "image": uploadedImageUrl,
                                "type": "sale_return",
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
                            "title": "Sale Return", // 👈 ADD THIS

                            "customerName": customerController.text.trim(),
                            "phone": phoneController.text.trim(), // 🔥 FIX
                            "receiptNo": receiptNo,
                            "date": selectedDate.toIso8601String(),

                            "invoiceNo": invoiceNoController.text.trim(), // 🔥 ADD
                            "invoiceDate": invoiceDate?.toIso8601String(), // 🔥 ADD

                            "items": billedItems.map((item) => {
                              "itemName": item["itemName"] ?? "",
                              "salePrice": item["salePrice"] ?? 0,
                              "qty": item["qty"] ?? 1,
                              "discount": item["discount"] ?? 0,
                            }).toList(),

                            "totalAmount": totalAmount,
                            "paidAmount": paidAmount,
                            "balanceDue": balanceDue,

                            "companyName": company["businessName"] ?? "",
                            "companyPhone": company["phone1"] ?? "",

                            "note": noteController.text.trim(),
                          };

                          /// 🖼️ SAVE AS IMAGE
                          if (value == "image") {
                            final file = await InvoiceUtils2.generateImage(data: data);

                            if (file != null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Image Saved")),
                              );
                            }
                          }

                          /// 📤 SHARE (WHATSAPP)
                          else if (value == "whatsapp") {
                            final file = await InvoiceUtils2.generateImage(data: data);

                            if (file != null) {
                              await InvoiceUtils2.shareFile(file);
                            }
                          }

                          /// 📄 SAVE AS PDF
                          else if (value == "pdf") {
                            final file = await InvoiceUtils2.generatePDF(data: data);

                            if (file != null) {
                              await InvoiceUtils2.shareFile(file);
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