import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddBankAccountPage extends StatefulWidget {
  @override
  State<AddBankAccountPage> createState() => _AddBankAccountPageState();
}

class _AddBankAccountPageState extends State<AddBankAccountPage> {

  // 🔹 Controllers
  TextEditingController bankNameController = TextEditingController();
  TextEditingController openingBalanceController = TextEditingController();
  TextEditingController dateController = TextEditingController();
  TextEditingController holderNameController = TextEditingController();
  TextEditingController accountNumberController = TextEditingController();
  TextEditingController ifscController = TextEditingController();
  TextEditingController branchController = TextEditingController();
  TextEditingController upiController = TextEditingController();

  bool printBankDetails = true;
  bool printUPI = false;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 🔥 DATE PICKER FUNCTION
  Future<void> selectDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        dateController.text =
        "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
      });
    }
  }

  // 🔥 SAVE DATA TO FIRESTORE
  Future<void> saveBankData() async {
    User? user = _auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("User not logged in")),
      );
      return;
    }

    try {
      await _firestore.collection("bank_accounts").add({
        "userId": user.uid,
        "mobile": user.phoneNumber ?? "",

        "bankName": bankNameController.text,
        "openingBalance": openingBalanceController.text,
        "date": dateController.text,

        "printBankDetails": printBankDetails,
        "printUPI": printUPI,

        "accountHolderName": holderNameController.text,
        "accountNumber": accountNumberController.text,
        "ifsc": ifscController.text,
        "branch": branchController.text,

        "upiId": upiController.text,

        "createdAt": FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Bank Account Saved Successfully")),
      );

      Navigator.pop(context);

    } catch (e) {
      print("Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error saving data")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F6F8),
      appBar: AppBar(
        title: Text("Add Bank Account"),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(12),
              child: Column(
                children: [

                  textField("Bank Name", controller: bankNameController),

                  SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: textField("Opening Balance",
                            controller: openingBalanceController),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: dateField(),
                      ),
                    ],
                  ),

                  SizedBox(height: 20),

                  switchTile(
                    "Print bank details on invoices",
                    printBankDetails,
                        (val) {
                      setState(() {
                        printBankDetails = val;
                      });
                    },
                  ),

                  switchTile(
                    "Print UPI QR Code on invoices",
                    printUPI,
                        (val) {
                      setState(() {
                        printUPI = val;
                      });
                    },
                  ),

                  SizedBox(height: 15),

                  if (printBankDetails) ...[
                    textField("Account Holder Name",
                        controller: holderNameController),
                    SizedBox(height: 10),
                    textField("Account Number *",
                        controller: accountNumberController),
                    SizedBox(height: 10),
                    textField("IFSC Code",
                        controller: ifscController, isSearch: true),
                    SizedBox(height: 10),
                    textField("Branch Name",
                        controller: branchController),
                  ],

                  if (printUPI) ...[
                    SizedBox(height: 10),
                    textField("UPI ID",
                        controller: upiController),
                  ],
                ],
              ),
            ),
          ),

          // 🔴 SAVE BUTTON
          Container(
            width: double.infinity,
            color: Colors.red,
            child: TextButton(
              onPressed: saveBankData,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text(
                  "Save",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  // 🔹 TextField
  Widget textField(String hint,
      {bool isSearch = false, TextEditingController? controller}) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        suffixIcon: isSearch ? Icon(Icons.search) : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }

  // 🔹 DATE FIELD (CLICKABLE)
  Widget dateField() {
    return TextField(
      controller: dateController,
      readOnly: true,
      onTap: selectDate,
      decoration: InputDecoration(
        labelText: "As On",
        suffixIcon: Icon(Icons.calendar_today),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }

  // 🔹 SWITCH
  Widget switchTile(String text, bool value, Function(bool) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(text)),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.blue,
          )
        ],
      ),
    );
  }
}