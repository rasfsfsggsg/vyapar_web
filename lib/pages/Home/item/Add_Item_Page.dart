import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'Select_Unit_Page.dart';
import 'tab/pricing_tab.dart';
import 'tab/stock_tab.dart';
import 'tab/category_popup.dart';

class AddItemPage1 extends StatefulWidget {
  @override
  _AddItemPageState createState() => _AddItemPageState();
}

class _AddItemPageState extends State<AddItemPage1> {
  TextEditingController itemController = TextEditingController();
  TextEditingController hsnController = TextEditingController();
  TextEditingController itemCodeController = TextEditingController();
  TextEditingController qtyController = TextEditingController(text: "1");
  /// PRICING
  TextEditingController saleController = TextEditingController();
  TextEditingController discountController = TextEditingController();
  TextEditingController wholesaleController = TextEditingController();
  TextEditingController minQtyController = TextEditingController();
  TextEditingController purchaseController = TextEditingController();

  bool isWholesale = false;

  /// STOCK
  TextEditingController openingStockController = TextEditingController();
  TextEditingController stockPriceController = TextEditingController();
  TextEditingController minStockController = TextEditingController();
  TextEditingController locationController = TextEditingController();
  TextEditingController dateController = TextEditingController();

  bool isPricingTab = true;

  String selectedUnit = "Edit Unit";
  String unitValue = "1 CTN = 1.0 KG";
  String selectedCategory = "Item Category";

  /// 🔥 SAVE FUNCTION
  Future<void> saveItem() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("User not logged in ❌")),
        );
        return;
      }

      if (itemController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Item name required ⚠️")),
        );
        return;
      }

      /// UNIQUE ITEM ID
      String itemId = FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .collection("items")
          .doc()
          .id;

      /// 🔥 ITEM DATA (RETURN + SAVE DONO KE LIYE)
      Map<String, dynamic> itemData = {
        "id": itemId,
        "itemName": itemController.text.trim(),
        "salePrice": double.tryParse(saleController.text) ?? 0,
        "qty": int.tryParse(qtyController.text) ?? 1,
        "discount": double.tryParse(discountController.text) ?? 0,

        /// EXTRA DATA
        "itemCode": itemCodeController.text.trim(),
        "category": selectedCategory,
        "hsnCode": hsnController.text.trim(),
        "unitName": selectedUnit,
        "unitValue": unitValue,
        "purchasePrice": double.tryParse(purchaseController.text) ?? 0,

        "wholesalePrice": isWholesale
            ? double.tryParse(wholesaleController.text) ?? 0
            : 0,

        "minWholesaleQty": isWholesale
            ? int.tryParse(minQtyController.text) ?? 0
            : 0,

        "openingStock": double.tryParse(openingStockController.text) ?? 0,

        "stockPrice": double.tryParse(stockPriceController.text) ?? 0,

        "minStock": int.tryParse(minStockController.text) ?? 0,

        "location": locationController.text,
        "stockDate": dateController.text,
        "createdAt": FieldValue.serverTimestamp(),
        "userId": user.uid,
      };

      /// 🔥 SINGLE SAVE (IMPORTANT)
      await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .collection("items")
          .doc(itemId)
          .set(itemData);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Item Saved Successfully ✅")),
      );

      /// 🔥 RETURN DATA
      Navigator.pop(context, itemData);

    } catch (e) {
      print("Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Save Failed ❌")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],

      /// 🔹 APPBAR
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Icon(Icons.arrow_back, color: Colors.black),
        ),
        title: Text("Add Item", style: TextStyle(color: Colors.black)),
      ),

      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(14),
              child: Column(
                children: [

                  /// ITEM NAME + UNIT
                  _box(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: itemController,
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  labelText: "Item Name *",
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        AddItemUnitPage(),
                                  ),
                                );

                                if (result != null) {
                                  setState(() {
                                    selectedUnit = "Edit Unit";
                                    unitValue = result;
                                  });
                                }
                              },
                              child: _pillButton(selectedUnit),
                            )
                          ],
                        ),

                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            unitValue,
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey),
                          ),
                        )
                      ],
                    ),
                  ),

                  SizedBox(height: 10),

                  /// ITEM CODE
                  _box(
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: itemCodeController,
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: "Item Code / Barcode",
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              itemCodeController.text =
                                  DateTime.now()
                                      .millisecondsSinceEpoch
                                      .toString();
                            });
                          },
                          child: _pillButton("Assign Code"),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 10),

                  /// CATEGORY
                  _box(
                    child: GestureDetector(
                      onTap: () async {
                        final result = await showCategoryPopup(context);
                        if (result != null) {
                          setState(() {
                            selectedCategory = result;
                          });
                        }
                      },
                      child: Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            selectedCategory,
                            style: TextStyle(
                              color:
                              selectedCategory == "Item Category"
                                  ? Colors.grey
                                  : Colors.black,
                            ),
                          ),
                          Icon(Icons.arrow_drop_down),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 10),


                  _box(
                    child: TextField(
                      controller: qtyController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        labelText: "Quantity *",
                      ),
                    ),
                  ),

                  SizedBox(height: 10),

                  /// HSN
                  _box(
                    child: TextField(
                      controller: hsnController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        labelText: "HSN/SAC Code",
                      ),
                    ),
                  ),

                  SizedBox(height: 15),

                  /// TABS
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() => isPricingTab = true);
                          },
                          child: Column(
                            children: [
                              Text("Pricing",
                                  style: TextStyle(
                                      color: isPricingTab
                                          ? Colors.red
                                          : Colors.grey)),
                              SizedBox(height: 5),
                              Container(
                                height: 2,
                                color: isPricingTab
                                    ? Colors.red
                                    : Colors.transparent,
                              )
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() => isPricingTab = false);
                          },
                          child: Column(
                            children: [
                              Text("Stock",
                                  style: TextStyle(
                                      color: !isPricingTab
                                          ? Colors.red
                                          : Colors.grey)),
                              SizedBox(height: 5),
                              Container(
                                height: 2,
                                color: !isPricingTab
                                    ? Colors.red
                                    : Colors.transparent,
                              )
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 10),

                  /// TAB SWITCH
                  AnimatedSwitcher(
                    duration: Duration(milliseconds: 300),
                    child: isPricingTab
                        ? PricingTab(
                      key: ValueKey(1),

                      /// 🔹 PRICING CONTROLLERS
                      salePriceController: saleController,
                      discountController: discountController,
                      wholesalePriceController: wholesaleController,
                      minWholesaleQtyController: minQtyController,
                      purchasePriceController: purchaseController,

                      /// 🔹 WHOLESALE TOGGLE
                      onWholesaleToggle: (val) {
                        isWholesale = val;
                      },
                    )
                        : StockTab(
                      key: ValueKey(2),

                      /// 🔹 STOCK CONTROLLERS
                      openingStockController: openingStockController,
                      priceController: stockPriceController,
                      minStockController: minStockController,
                      locationController: locationController,
                      dateController: dateController,
                    ),
                  ),
                ],
              ),
            ),
          ),

          /// SAVE BUTTON
          GestureDetector(
            onTap: saveItem,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(16),
              color: Colors.red,
              child: Center(
                child: Text(
                  "Save",
                  style: TextStyle(
                      color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _box({required Widget child}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: child,
    );
  }

  Widget _pillButton(String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(color: Colors.blue),
      ),
    );
  }
}