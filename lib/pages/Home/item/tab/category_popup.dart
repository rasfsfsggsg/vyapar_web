import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<String?> showCategoryPopup(BuildContext context) async {
  TextEditingController searchController = TextEditingController();
  TextEditingController addController = TextEditingController();

  String? selectedCategory;

  User? user = FirebaseAuth.instance.currentUser;
  CollectionReference categoryRef = FirebaseFirestore.instance
      .collection('users')
      .doc(user!.uid)
      .collection('categories');

  return await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white, // ✅ pure white bg
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.75,
            padding: EdgeInsets.all(16),
            child: Column(
              children: [

                /// TOP BAR
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Select Category",
                        style: TextStyle(fontSize: 18)),
                    IconButton(
                      icon: Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    )
                  ],
                ),

                SizedBox(height: 10),

                /// SEARCH
                TextField(
                  controller: searchController,
                  decoration: InputDecoration(
                    hintText: "Search Category",
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {});
                  },
                ),

                SizedBox(height: 10),

                /// ADD CATEGORY
                GestureDetector(
                  onTap: () async {
                    showDialog(
                      context: context,
                      builder: (_) {
                        return AlertDialog(
                          title: Text("Add Category"),
                          content: TextField(
                            controller: addController,
                            decoration: InputDecoration(
                              hintText: "Enter category",
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text("Cancel"),
                            ),
                            ElevatedButton(
                              onPressed: () async {
                                if (addController.text.isNotEmpty) {
                                  await categoryRef.add({
                                    'name': addController.text.trim(),
                                  });
                                  addController.clear();
                                  Navigator.pop(context);
                                }
                              },
                              child: Text("Add"),
                            )
                          ],
                        );
                      },
                    );
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Add New Category",
                          style: TextStyle(color: Colors.blue)),
                      Icon(Icons.add, color: Colors.blue),
                    ],
                  ),
                ),

                Divider(),

                /// CATEGORY LIST (REALTIME)
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: categoryRef.snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return Center(child: CircularProgressIndicator());
                      }

                      var docs = snapshot.data!.docs;

                      /// SEARCH FILTER
                      var filtered = docs.where((doc) {
                        String name = doc['name'].toString().toLowerCase();
                        return name.contains(
                            searchController.text.toLowerCase());
                      }).toList();

                      if (filtered.isEmpty) {
                        return Center(child: Text("No Categories"));
                      }

                      return ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          var data = filtered[index];
                          String name = data['name'];

                          return Row(
                            children: [
                              Expanded(
                                child: CheckboxListTile(
                                  title: Text(name),
                                  value: selectedCategory == name,
                                  onChanged: (value) {
                                    setState(() {
                                      selectedCategory = name;
                                    });
                                  },
                                ),
                              ),

                              /// DELETE BUTTON
                              IconButton(
                                icon: Icon(Icons.delete, color: Colors.red),
                                onPressed: () async {
                                  await categoryRef
                                      .doc(data.id)
                                      .delete();
                                },
                              )
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),

                /// APPLY BUTTON
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(context, selectedCategory);
                    },
                    child: Text("Apply"),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}