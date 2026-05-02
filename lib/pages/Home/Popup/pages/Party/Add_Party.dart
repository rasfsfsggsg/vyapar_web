import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';

import 'AddPartyDetailsPage.dart'; // 👈 NEW PAGE IMPORT

class AddPartyPage extends StatefulWidget {
  @override
  _AddPartyPageState createState() => _AddPartyPageState();
}

class _AddPartyPageState extends State<AddPartyPage> {
  TextEditingController partyController = TextEditingController();
  TextEditingController gstController = TextEditingController();

  List<Contact> contacts = [];
  List<Contact> filteredContacts = [];

  bool showDropdown = false;

  @override
  void initState() {
    super.initState();
    fetchContacts();
  }

  /// 🔹 Fetch Contacts
  Future<void> fetchContacts() async {
    if (await Permission.contacts.request().isGranted) {
      final allContacts =
      await FlutterContacts.getContacts(withProperties: true);

      setState(() {
        contacts = allContacts;
        filteredContacts = allContacts;
      });
    }
  }

  /// 🔹 Filter
  void filterContacts(String query) {
    setState(() {
      filteredContacts = contacts.where((contact) {
        return contact.displayName
            .toLowerCase()
            .contains(query.toLowerCase());
      }).toList();
    });
  }

  /// 🔹 NAVIGATE FUNCTION
  void goToDetails({required String name, String phone = ""}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddPartyDetailsPage(
          name: name,
          phone: phone,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F6FA),

      /// 🔵 APPBAR
      appBar: AppBar(
        backgroundColor: Colors.blue,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
        title: Text(
          "Add New Party",
          style: TextStyle(color: Colors.white),
        ),
      ),

      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    /// 🔹 LABEL
                    Text(
                      "Party Name *",
                      style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 6),

                    /// 🔹 TEXTFIELD
                    TextField(
                      controller: partyController,
                      onTap: () {
                        setState(() {
                          showDropdown = true;
                        });
                      },
                      onChanged: (value) {
                        filterContacts(value);
                      },

                      /// 👇 ENTER PRESS → NEXT PAGE
                      onSubmitted: (value) {
                        if (value.isNotEmpty) {
                          goToDetails(name: value);
                        }
                      },

                      decoration: InputDecoration(
                        hintText: "e.g. Ram Prasad",
                        filled: true,
                        fillColor: Colors.white,
                        prefixIcon: Icon(Icons.person, color: Colors.blue),
                        suffixIcon:
                        Icon(Icons.arrow_drop_down, color: Colors.blue),
                        contentPadding:
                        EdgeInsets.symmetric(vertical: 15, horizontal: 10),

                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),

                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                          BorderSide(color: Colors.grey.shade300),
                        ),

                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                          BorderSide(color: Colors.blue, width: 2),
                        ),
                      ),
                    ),

                    SizedBox(height: 10),

                    /// 🔽 DROPDOWN
                    if (showDropdown)
                      Container(
                        height: 250,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border:
                          Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(color: Colors.black12, blurRadius: 5)
                          ],
                        ),
                        child: ListView.builder(
                          itemCount: filteredContacts.length,
                          itemBuilder: (context, index) {
                            final contact = filteredContacts[index];

                            String phone =
                            contact.phones.isNotEmpty
                                ? contact.phones.first.number
                                : "";

                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.blue.shade100,
                                child: Icon(Icons.person,
                                    color: Colors.blue),
                              ),
                              title: Text(contact.displayName),
                              subtitle: Text(phone),

                              /// 👇 CONTACT SELECT → NEXT PAGE
                              onTap: () {
                                goToDetails(
                                  name: contact.displayName,
                                  phone: phone,
                                );
                              },
                            );
                          },
                        ),
                      ),

                    SizedBox(height: 20),

                    /// 🔹 GST FIELD
                    TextField(
                      controller: gstController,
                      decoration: InputDecoration(
                        hintText: "GSTIN",
                        filled: true,
                        fillColor: Colors.white,
                        prefixIcon:
                        Icon(Icons.receipt, color: Colors.blue),

                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),

                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                          BorderSide(color: Colors.grey.shade300),
                        ),

                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                          BorderSide(color: Colors.blue, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          /// 🔹 SAVE BUTTON → NEXT PAGE
          GestureDetector(
            onTap: () {
              if (partyController.text.isNotEmpty) {
                goToDetails(name: partyController.text);
              }
            },
            child: Container(
              height: 55,
              width: double.infinity,
              margin: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  "Save Party",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}