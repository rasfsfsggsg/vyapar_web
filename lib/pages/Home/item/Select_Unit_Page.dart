import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'Add_Item_Page.dart';

class AddItemUnitPage extends StatefulWidget {
  const AddItemUnitPage({super.key});

  @override
  State<AddItemUnitPage> createState() => _AddItemUnitPageState();
}

class _AddItemUnitPageState extends State<AddItemUnitPage> {
  List<String> units = [
    "CARTONS (Ctn)",
    "KILOGRAMS (Kg)",
    "QUINTAL (Qtl)",
    "BOTTLES (Btl)",
    "PIECES (Pcs)",
    "ROLLS (Rol)",
    "NUMBERS (Nos)",
    "PAIRS (Prs)",
    "TABLETS (Tbs)",
    "MILILITRE (Ml)",
    "BUNDLES (Bdl)",
    "BOX (Box)",
    "SQUARE METERS (Sqm)",
    "BAGS (Bag)",
    "CANS (Can)",
    "SQUARE FEET (Sqf)",
    "LITRE (Ltr)",
    "DOZENS (Dzn)",
    "PACKS (Pac)",
    "GRAMMES (Gm)",
    "METERS (Mtr)",
  ];

  String? primaryUnit;
  String? secondaryUnit;

  int selectedConversion = 0;
  bool isSaving = false;

  List<Map<String, dynamic>> savedConversions = [];
  int? selectedSavedIndex;

  TextEditingController searchController = TextEditingController();
  TextEditingController conversionController1 = TextEditingController();

  Future<void> saveConversion() async {
    if (primaryUnit == null ||
        secondaryUnit == null ||
        conversionController1.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Fill all fields")),
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      String primary = primaryUnit!.split(' ')[0];
      String secondary = secondaryUnit!.split(' ')[0];

      /// 🔥 CASE 1: USER SELECTED SAVED VALUE
      if (selectedSavedIndex != null && selectedSavedIndex != -1) {
        String value = savedConversions[selectedSavedIndex!]['value'];

        /// ❌ FIRESTORE ME DOBARA SAVE NAHI KARENGE
        /// ✅ SIRF SELECT KARKE RETURN
        Navigator.pop(context, "$primary = $value $secondary");
        return;
      }

      /// 🔥 CASE 2: MANUAL VALUE → SAVE IN FIRESTORE
      final user = FirebaseAuth.instance.currentUser;

      await FirebaseFirestore.instance
          .collection("users")
          .doc(user!.uid)
          .collection("unitConversions")
          .add({
        "primary": primary,
        "secondary": secondary,
        "value": conversionController1.text,
        "timestamp": FieldValue.serverTimestamp(),
      });

      await fetchConversion();

      Navigator.pop(
          context, "$primary = ${conversionController1.text} $secondary");

    } catch (e) {
      print(e);
    }

    setState(() => isSaving = false);
  }
  /// 🔥 FETCH MULTIPLE
  Future<void> fetchConversion() async {
    final user = FirebaseAuth.instance.currentUser;

    String primary = primaryUnit!.split(' ')[0];
    String secondary = secondaryUnit!.split(' ')[0];

    final snapshot = await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .collection("unitConversions")
        .where("primary", isEqualTo: primary)
        .where("secondary", isEqualTo: secondary)
        .get();

    setState(() {
      savedConversions = snapshot.docs
          .map((e) => {"id": e.id, ...e.data()})
          .toList();
      selectedSavedIndex = null;
    });
  }

  /// 🔥 DELETE
  Future<void> deleteConversion(String id) async {
    final user = FirebaseAuth.instance.currentUser;

    await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .collection("unitConversions")
        .doc(id)
        .delete();

    await fetchConversion();
  }

  /// 🔹 UNIT PICKER
  void openUnitDialog(bool isPrimary) {
    List<String> filteredUnits = List.from(units);

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setStateSheet) {
          return Container(
            height: 500,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: searchController,
                  decoration: const InputDecoration(
                    hintText: "Search Unit",
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) {
                    setStateSheet(() {
                      filteredUnits = units
                          .where((e) =>
                          e.toLowerCase().contains(value.toLowerCase()))
                          .toList();
                    });
                  },
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: filteredUnits.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        title: Text(filteredUnits[index]),
                        onTap: () async {
                          setState(() {
                            if (isPrimary) {
                              primaryUnit = filteredUnits[index];
                            } else {
                              secondaryUnit = filteredUnits[index];
                            }
                          });

                          Navigator.pop(context);

                          if (primaryUnit != null &&
                              secondaryUnit != null) {
                            await fetchConversion();
                          }
                        },
                      );
                    },
                  ),
                )
              ],
            ),
          );
        });
      },
    );
  }

  /// 🔹 UI
  Widget conversionSection() {
    if (primaryUnit == null || secondaryUnit == null) return SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        const Divider(),

        const Text("Select Conversion Rate",
            style: TextStyle(fontWeight: FontWeight.bold)),

        /// 🔥 SAVED LIST WITH DELETE
        ...List.generate(savedConversions.length, (index) {
          final item = savedConversions[index];

          return Row(
            children: [
              Radio(
                value: index,
                groupValue: selectedSavedIndex,
                onChanged: (val) {
                  setState(() {
                    selectedSavedIndex = index;
                    conversionController1.text = item['value'];
                  });
                },
              ),
              Expanded(
                child: Text(
                    "1 ${primaryUnit!.split(
                        ' ')[0]} = ${item['value']} ${secondaryUnit!.split(
                        ' ')[0]}"),
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => deleteConversion(item['id']),
              )
            ],
          );
        }),

        /// 🔥 MANUAL
        Row(
          children: [
            Radio(
              value: -1,
              groupValue: selectedSavedIndex,
              onChanged: (val) {
                setState(() {
                  selectedSavedIndex = -1;
                });
              },
            ),
            Expanded(
              child: Row(
                children: [
                  Text("1 ${primaryUnit!.split(' ')[0]} = "),
                  SizedBox(
                    width: 80,
                    child: TextField(
                      controller: conversionController1,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(secondaryUnit!.split(' ')[0]),
                ],
              ),
            )
          ],
        ),
      ],
    );
  }

  void resetForm() {
    setState(() {
      primaryUnit = null;
      secondaryUnit = null;
      conversionController1.clear();
      savedConversions.clear();
      selectedSavedIndex = null;
    });
  }


  Widget unitField(String hint, String? value, bool isPrimary) {
    return GestureDetector(
      onTap: () => openUnitDialog(isPrimary),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade400),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              value ?? hint,
              style: TextStyle(
                fontSize: 16,
                color: value == null ? Colors.grey : Colors.black,
              ),
            ),
            const Icon(Icons.keyboard_arrow_down),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      appBar: AppBar(
        backgroundColor: const Color(0xFF1976D2),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Add Item Unit",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),

      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [

                  /// 🔥 PRIMARY UNIT
                  GestureDetector(
                    onTap: () => openUnitDialog(true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade400),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            primaryUnit ?? "Primary Unit",
                            style: TextStyle(
                              fontSize: 16,
                              color: primaryUnit == null
                                  ? Colors.grey
                                  : Colors.black,
                            ),
                          ),
                          const Icon(Icons.keyboard_arrow_down),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// 🔥 SECONDARY UNIT
                  GestureDetector(
                    onTap: () => openUnitDialog(false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade400),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            secondaryUnit ?? "Secondary Unit",
                            style: TextStyle(
                              fontSize: 16,
                              color: secondaryUnit == null
                                  ? Colors.grey
                                  : Colors.black,
                            ),
                          ),
                          const Icon(Icons.keyboard_arrow_down),
                        ],
                      ),
                    ),
                  ),

                  /// 🔥 CONVERSION
                  conversionSection(),
                ],
              ),
            ),
          ),

          /// 🔥 BUTTONS
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: resetForm,
                  child: Container(
                    height: 55,
                    color: Colors.grey.shade300,
                    child: const Center(
                      child: Text(
                        "Save & New",
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: isSaving ? null : saveConversion,
                  child: Container(
                    height: 55,
                    color: Colors.blue,
                    child: Center(
                      child: isSaving
                          ? const CircularProgressIndicator(
                          color: Colors.white)
                          : const Text(
                        "Save",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}