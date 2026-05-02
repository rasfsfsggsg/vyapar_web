import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../../utils/states_list.dart';
import 'party_settings_drawer.dart';

class AddPartyDetailsPage extends StatefulWidget {
  final String name;
  final String phone;

  AddPartyDetailsPage({required this.name, required this.phone});

  @override
  _AddPartyDetailsPageState createState() =>
      _AddPartyDetailsPageState();
}

class _AddPartyDetailsPageState
    extends State<AddPartyDetailsPage> {

  /// CONTROLLERS
  TextEditingController nameController = TextEditingController();
  TextEditingController gstController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController openingBalController = TextEditingController();
  TextEditingController billingController = TextEditingController();
  TextEditingController shippingController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController field1Controller = TextEditingController();
  TextEditingController field2Controller = TextEditingController();
  TextEditingController field3Controller = TextEditingController();

  /// GROUP
  String selectedGroup = "Select Group";
  List<String> groups = ["Retail", "Wholesale"];
  bool isLoading = false;
  String? partyId; // 🔥 update ke liye


  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? userPhone;

  /// DRAWER KEY
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  /// SETTINGS FLAGS
  bool showGSTIN = true;
  bool showShipping = true;
  bool showPrintShipping = true;
  bool showGrouping = false;

  bool showField1 = false;
  bool showField2 = false;
  bool showField3 = false;
  bool showDateField = false;

  String field1Name = "Additional Field 1";
  String field2Name = "Additional Field 2";
  String field3Name = "Additional Field 3";

  String selectedType = "pay";
  String date = DateFormat('dd/MM/yyyy').format(DateTime.now());

  /// DROPDOWNS
  String gstType = "Unregistered/Consumer";
  String selectedState = "Rajasthan";

  List<String> gstTypes = [
    "Unregistered/Consumer",
    "Registered - Regular",
    "Registered - Composite"
  ];

  @override
  void initState() {
    super.initState();

    nameController.text = widget.name;
    phoneController.text = widget.phone;

    final user = _auth.currentUser;
    userPhone = user?.phoneNumber; // 🔥 yaha se milega number
  }

  Future<String?> getFieldNameDialog() async {
    TextEditingController controller = TextEditingController();

    return await showDialog<String>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text("Enter Field Name"),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(hintText: "Field Name"),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, controller.text);
              },
              child: Text("Save"),
            ),
          ],
        );
      },
    );
  }
  Future<void> fetchPartyById(String id) async {
    if (userPhone == null) return;

    try {
      var doc = await _firestore
          .collection("users")
          .doc(userPhone)
          .collection("parties")
          .doc(id)
          .get();

      if (doc.exists) {
        var data = doc.data()!;

        setState(() {
          partyId = id; // 🔥 important

          nameController.text = data["name"] ?? "";
          phoneController.text = data["phone"] ?? "";
          gstController.text = data["gst"] ?? "";
          openingBalController.text = data["opening_balance"] ?? "";
          billingController.text = data["billing_address"] ?? "";
          shippingController.text = data["shipping_address"] ?? "";
          emailController.text = data["email"] ?? "";

          gstType = data["gst_type"] ?? gstType;
          selectedState = data["state"] ?? selectedState;
          date = data["date"] ?? date;
        });
      }

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Fetch Error: $e")),
      );
    }
  }
  /// DATE PICKERonField1Changed: (val) async {
  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        date = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  Future<void> saveParty() async {
    if (userPhone == null) return;

    setState(() => isLoading = true);

    try {
      String docId = phoneController.text.trim(); // ✅ FIXED ID

      Map<String, dynamic> data = {
        "id": docId,
        "name": nameController.text,
        "phone": phoneController.text,
        "gst": gstController.text,
        "opening_balance": openingBalController.text,
        "billing_address": billingController.text,
        "shipping_address": shippingController.text,
        "email": emailController.text,
        "gst_type": gstType,
        "state": selectedState,
        "date": date,
        "updated_at": FieldValue.serverTimestamp(),
      };

      await _firestore
          .collection("users")
          .doc(userPhone)
          .collection("parties")
          .doc(docId) // ✅ SAME ID ALWAYS
          .set(data, SetOptions(merge: true));

      setState(() {
        partyId = docId;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Saved / Updated Successfully")),
      );

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    setState(() => isLoading = false);
  }
  Future<void> fetchParty() async {
    if (userPhone == null || phoneController.text.isEmpty) return;

    try {
      String docId = phoneController.text.trim();

      print("Fetching ID: $docId"); // 🔍 DEBUG

      var doc = await _firestore
          .collection("users")
          .doc(userPhone)
          .collection("parties")
          .doc(docId)
          .get();

      print("Doc exists: ${doc.exists}"); // 🔍 DEBUG

      if (doc.exists) {
        var data = doc.data()!;
        print("Data: $data"); // 🔍 DEBUG

        setState(() {
          partyId = docId;

          nameController.text = data["name"] ?? "";
          gstController.text = data["gst"] ?? "";
          openingBalController.text = data["opening_balance"] ?? "";
          billingController.text = data["billing_address"] ?? "";
          shippingController.text = data["shipping_address"] ?? "";
          emailController.text = data["email"] ?? "";

          gstType = data["gst_type"] ?? gstType;
          selectedState = data["state"] ?? selectedState;
          date = data["date"] ?? date;
        });

      } else {
        print("❌ No document found");
      }

    } catch (e) {
      print("🔥 ERROR: $e"); // 🔍 DEBUG
    }
  }
  /// GROUP POPUP
  void showAddGroupDialog() {
    TextEditingController groupController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text("Add Group"),
          content: TextField(
            controller: groupController,
            decoration: InputDecoration(hintText: "Enter group name"),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                if (groupController.text.isNotEmpty) {
                  setState(() {
                    groups.add(groupController.text);
                    selectedGroup = groupController.text;
                  });
                }
                Navigator.pop(context);
              },
              child: Text("Add"),
            ),
          ],
        );
      },
    );
  }
  InputDecoration fieldDecoration(String label) {
    return InputDecoration(
      labelText: label,
      floatingLabelBehavior: FloatingLabelBehavior.always,

      filled: true,
      fillColor: Colors.white,

      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),

      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.blue, width: 1.5), // 🔵 always blue
      ),

      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.blue, width: 2), // 🔵 focus thick
      ),

      border: OutlineInputBorder(
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,

      drawer: PartySettingsDrawer(
        showGSTIN: showGSTIN,
        showShipping: showShipping,
        showPrintShipping: showPrintShipping,
        showGrouping: showGrouping,
        showField1: showField1,
        showField2: showField2,
        showField3: showField3,
        showDateField: showDateField,

        onGSTINChanged: (val) => setState(() => showGSTIN = val),
        onShippingChanged: (val) => setState(() => showShipping = val),
        onPrintShippingChanged: (val) => setState(() => showPrintShipping = val),
        onGroupingChanged: (val) => setState(() => showGrouping = val),
        onField1Changed: (val) async {
          if (val) {
            String? name = await getFieldNameDialog();
            if (name != null && name.isNotEmpty) {
              field1Name = name;
            }
          }
          setState(() => showField1 = val);
        },

        onField2Changed: (val) async {
          if (val) {
            String? name = await getFieldNameDialog();
            if (name != null && name.isNotEmpty) {
              field2Name = name;
            }
          }
          setState(() => showField2 = val);
        },

        onField3Changed: (val) async {
          if (val) {
            String? name = await getFieldNameDialog();
            if (name != null && name.isNotEmpty) {
              field3Name = name;
            }
          }
          setState(() => showField3 = val);
        },
        onDateFieldChanged: (val) => setState(() => showDateField = val),
      ),

      appBar: AppBar(
        backgroundColor: Colors.blue, // 🔵 Blue color
        elevation: 0,

        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context); // 🔥 Back screen
          },
        ),

        title: Text(
          "Add New Party",
          style: TextStyle(color: Colors.white),
        ),

        actions: [
          IconButton(
            icon: Icon(Icons.settings, color: Colors.white),
            onPressed: () {
              _scaffoldKey.currentState!.openDrawer();
            },
          ),
        ],
      ),

      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  TextField(
                    controller: nameController,
                    decoration: fieldDecoration("Party Name*"),
                  ),
                  SizedBox(height: 10),

                  if (showGSTIN)
                    TextField(
                      controller: gstController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: fieldDecoration("GSTIN"),
                    ),

                  SizedBox(height: 10),

                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    onChanged: (val) {
                      print("Typing: $val"); // 🔍 DEBUG

                      if (val.length == 10) {
                        fetchParty();
                      }
                    },                   decoration: fieldDecoration("Contact Number"),
                  ),

                  SizedBox(height: 10),

                  /// OPENING + DATE PICKER
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: openingBalController,
                          keyboardType: TextInputType.number,
                          decoration: fieldDecoration("Opening Bal."),
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: InkWell(
                          onTap: pickDate,
                          child: InputDecorator(
                            decoration: fieldDecoration("Date"),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(date),
                                Icon(Icons.calendar_today, size: 18, color: Colors.blue),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  if (showDateField)
                    InkWell(
                      onTap: pickDate,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text("Extra Date: $date"),
                      ),
                    ),

                  if (showGrouping) ...[
                    SizedBox(height: 12),

                    InkWell(
                      onTap: showAddGroupDialog,
                      child: InputDecorator(
                        decoration: fieldDecoration("Group"), // 🔵 same as TextField
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              selectedGroup == "Select Group"
                                  ? "Select Group"
                                  : selectedGroup,
                              style: TextStyle(
                                color: selectedGroup == "Select Group"
                                    ? Colors.grey
                                    : Colors.black,
                              ),
                            ),
                            Icon(Icons.arrow_drop_down, color: Colors.blue),
                          ],
                        ),
                      ),
                    ),
                  ],

                  SizedBox(height: 10),

                  /// BILLING
                  TextField(
                    controller: billingController,
                    decoration: fieldDecoration("Billing Address"),
                  ),
                  SizedBox(height: 12),


                  if (showShipping)
                    TextField(
                      controller: shippingController,
                      decoration: fieldDecoration("Shipping Address"),
                    ),

                  SizedBox(height: 10),

                  TextField(
                    controller: emailController,
                    decoration: fieldDecoration("Email Address"),
                  ),
                  SizedBox(height: 12),


                  /// GST TYPE
                  DropdownButtonFormField(
                    value: gstType,
                    decoration: fieldDecoration("GST Type"),
                    items: gstTypes.map((e) {
                      return DropdownMenuItem(
                        value: e,
                        child: Text(e),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        gstType = val.toString();
                      });
                    },
                  ),

                  SizedBox(height: 10),

                  /// STATE
                  DropdownButtonFormField(
                    value: selectedState,
                    decoration: fieldDecoration("State"),
                    items: StatesList.states.map((state) {
                      return DropdownMenuItem(
                        value: state,
                        child: Text(state),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        selectedState = val.toString();
                      });
                    },
                  ),

                  SizedBox(height: 20),

                  if (showField1)
                    TextField(
                      controller: field1Controller,
                      decoration: fieldDecoration(field1Name),
                    ),

                  SizedBox(height: 12),


                  if (showField2)
                    TextField(
                      controller: field2Controller,
                      decoration: fieldDecoration(field2Name),
                    ),

                  if (showField3)
                    TextField(
                      controller: field3Controller,
                      decoration: fieldDecoration(field3Name),
                    ),
                ],
              ),
            ),
          ),

          Padding(
            padding: EdgeInsets.fromLTRB(12, 8, 12, 18), // 🔥 bottom gap + side spacing
            child: GestureDetector(
              onTap: isLoading ? null : saveParty,
              child: Container(
                height: 55,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.blue, // 🔵 blue button
                  borderRadius: BorderRadius.circular(8), // 🔥 smooth corner
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.3),
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    )
                  ],
                ),
                child: Center(
                  child: isLoading
                      ? SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : Text(
                    partyId == null ? "Save Party" : "Update Party",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600, // 🔥 bold text
                    ),
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
} 