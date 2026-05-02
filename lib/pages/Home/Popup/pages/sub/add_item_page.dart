import 'package:flutter/material.dart';

import '../../../item/Add_Item_Page.dart';
import '../../../item/Select_Unit_Page.dart';

class AddItemPage extends StatefulWidget {
  @override
  _AddItemPageState createState() => _AddItemPageState();
}

class _AddItemPageState extends State<AddItemPage> {
  TextEditingController itemNameController = TextEditingController();
  TextEditingController qtyController = TextEditingController();
  TextEditingController rateController = TextEditingController();
  TextEditingController extraController = TextEditingController(); // 🔹 New field

  String selectedUnit = "Unit";
  String selectedTax = "Without Tax";

  // 🔹 Blue Border Style
  OutlineInputBorder blueBorder = OutlineInputBorder(
    borderSide: BorderSide(color: Colors.blue),
  );

  // 🔹 Popup for Item Selection
  void showItemPopup() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: Icon(Icons.add, color: Colors.blue),
                  title: Text("Add New Item"),
                  onTap: () {
                    Navigator.pop(context);

                    // 🔹 Open Same Page Again
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddItemUnitPage(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  InputDecoration inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      enabledBorder: blueBorder,
      focusedBorder: blueBorder,
      border: blueBorder,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // 🔹 AppBar
      appBar: AppBar(
        title: Text(
          "Add Items to Credit Note",
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: IconThemeData(color: Colors.black),
        actions: [
          IconButton(
            icon: Icon(Icons.settings, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // 🔹 Item Name (Tap → Popup)
            GestureDetector(
              onTap: showItemPopup,
              child: AbsorbPointer(
                child: TextField(
                  controller: itemNameController,
                  decoration: inputDecoration("Item Name"),
                ),
              ),
            ),

            SizedBox(height: 12),

            // 🔹 NEW FIELD (Extra / Count / Description)
            TextField(
              controller: extraController,
              decoration: inputDecoration("Enter Description / Count"),
            ),

            SizedBox(height: 12),

            // 🔹 Quantity & Unit
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: qtyController,
                    keyboardType: TextInputType.number,
                    decoration: inputDecoration("Quantity"),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedUnit,
                    items: ["Unit", "Kg", "Litre"]
                        .map((e) => DropdownMenuItem(
                      value: e,
                      child: Text(e),
                    ))
                        .toList(),
                    onChanged: (val) {
                      setState(() {
                        selectedUnit = val!;
                      });
                    },
                    decoration: InputDecoration(
                      enabledBorder: blueBorder,
                      focusedBorder: blueBorder,
                      border: blueBorder,
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 12),

            // 🔹 Rate & Tax
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: rateController,
                    keyboardType: TextInputType.number,
                    decoration: inputDecoration("Rate (Price/Unit)"),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedTax,
                    items: ["Without Tax", "With Tax"]
                        .map((e) => DropdownMenuItem(
                      value: e,
                      child: Text(e),
                    ))
                        .toList(),
                    onChanged: (val) {
                      setState(() {
                        selectedTax = val!;
                      });
                    },
                    decoration: InputDecoration(
                      enabledBorder: blueBorder,
                      focusedBorder: blueBorder,
                      border: blueBorder,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),

      // 🔹 Bottom Buttons with spacing
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 10), // 🔹 bottom space added
        child: Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: () {},
                child: Text("Save & New"),
                style: TextButton.styleFrom(
                  backgroundColor: Colors.grey[200],
                  foregroundColor: Colors.black,
                  padding: EdgeInsets.symmetric(vertical: 18),
                ),
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text("Save"),
                style: TextButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}