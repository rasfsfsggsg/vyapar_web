import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'pages/home_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/items_page.dart';
import 'pages/menu_page.dart';
import 'pages/report_page.dart';
import 'drawer/right_drawer.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String companyName = "Enter Company Name";
  String? userId;

  final TextEditingController companyController = TextEditingController();

  final List<Widget> _pages = [
    HomePage(),
    TransactionListPage(),
    ItemsPage(),
    ReportPage(),
    BusinessProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    initUser();
  }

  // ✅ SAFE USER INIT
  Future<void> initUser() async {
    final user = _auth.currentUser;

    if (user != null) {
      userId = user.uid; // ✅ BEST PRACTICE
      await fetchCompanyName();
    }
  }

  // ✅ SAFE FIRESTORE FETCH
  Future<void> fetchCompanyName() async {
    if (userId == null) return;

    try {
      final doc =
      await _firestore.collection("users").doc(userId).get();

      if (doc.exists) {
        final data = doc.data()!;
        setState(() {
          companyName = data["companyName"] ?? "Enter Company Name";
        });
      }
    } catch (e) {
      debugPrint("Firestore Fetch Error: $e");
    }
  }

  // ✅ SAFE UPDATE
  Future<void> updateCompanyName(String name) async {
    if (userId == null) return;

    try {
      await _firestore.collection("users").doc(userId).set({
        "companyName": name,
        "updatedAt": DateTime.now(),
      }, SetOptions(merge: true));

      setState(() {
        companyName = name;
      });
    } catch (e) {
      debugPrint("Firestore Update Error: $e");
    }
  }

  void showEditDialog() {
    companyController.text = companyName;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Edit Company Name"),
          content: TextField(
            controller: companyController,
            decoration: InputDecoration(hintText: "Enter Company Name"),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                String newName = companyController.text.trim();
                if (newName.isNotEmpty) {
                  await updateCompanyName(newName);
                  Navigator.pop(context);
                }
              },
              child: Text("Save"),
            ),
          ],
        );
      },
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // ✅ RESPONSIVE APP BAR
  Widget customAppBar(bool isDesktop) {
    return Container(
      height: isDesktop ? 90 : 100,
      padding: EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0288D1), Color(0xFF26C6DA)],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 1200),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.business, color: Colors.white),
                ),
                SizedBox(width: 12),

                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              companyName,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: isDesktop ? 20 : 18,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.edit, color: Colors.white),
                            onPressed: showEditDialog,
                          )
                        ],
                      ),
                      Text(
                        "Manage your business 🚀",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      )
                    ],
                  ),
                ),

                IconButton(
                  icon: Icon(Icons.notifications, color: Colors.white),
                  onPressed: () {},
                ),
                IconButton(
                  icon: Icon(Icons.settings, color: Colors.white),
                  onPressed: () {
                    _scaffoldKey.currentState?.openEndDrawer();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ✅ DESKTOP SIDEBAR
  Widget sideMenu() {
    return Container(
      width: 220,
      color: Colors.white,
      child: Column(
        children: [
          SizedBox(height: 40),
          navItem(Icons.home, "Home", 0),
          navItem(Icons.bar_chart, "Dashboard", 1),
          navItem(Icons.inventory, "Items", 2),
          navItem(Icons.receipt_long, "Reports", 3),
          navItem(Icons.person, "Account", 4),
        ],
      ),
    );
  }

  Widget navItem(IconData icon, String label, int index) {
    bool selected = _selectedIndex == index;

    return ListTile(
      leading: Icon(icon,
          color: selected ? Color(0xFF0288D1) : Colors.grey),
      title: Text(label),
      selected: selected,
      onTap: () => _onItemTapped(index),
    );
  }

  // ✅ MOBILE NAV
  Widget bottomNavBar() {
    return Container(
      margin: EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          colors: [Color(0xFF0288D1), Color(0xFF26C6DA)],
        ),
      ),
      child: BottomNavigationBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: "Dashboard"),
          BottomNavigationBarItem(icon: Icon(Icons.inventory), label: "Items"),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: "Reports"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Account"),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    bool isDesktop = width > 900;

    return Scaffold(
      key: _scaffoldKey,

      body: Row(
        children: [
          if (isDesktop) sideMenu(),

          Expanded(
            child: Column(
              children: [
                customAppBar(isDesktop),

                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: 1200),
                      child: Container(
                        margin: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: _pages[_selectedIndex],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

      endDrawer: isDesktop ? null : RightDrawer(),
      bottomNavigationBar: isDesktop ? null : bottomNavBar(),
    );
  }
}