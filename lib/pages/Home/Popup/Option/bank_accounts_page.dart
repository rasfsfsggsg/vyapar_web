import 'package:flutter/material.dart';
import 'bank/add_bank_account_page.dart';

class BankAccountsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F6F8),
      appBar: AppBar(
        backgroundColor: Color(0xFF4B4F8F),
        elevation: 0,
        leading: Icon(Icons.arrow_back),
        title: Text("Bank Accounts"),
      ),

      body: Column(
        children: [
          // 🔷 Top Illustration Section
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(top: 20, bottom: 30),
            decoration: BoxDecoration(
              color: Color(0xFF4B4F8F),
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                SizedBox(height: 10),

                // Circle Illustration (approx)
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      height: 140,
                      width: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white24,
                          width: 1,
                        ),
                      ),
                    ),

                    Icon(Icons.account_balance,
                        size: 50, color: Colors.white),

                    // Small icons around (approx)
                    Positioned(
                      top: 10,
                      child: smallCircle(Icons.account_balance_wallet),
                    ),
                    Positioned(
                      left: 10,
                      child: smallCircle(Icons.qr_code),
                    ),
                    Positioned(
                      right: 10,
                      child: smallCircle(Icons.lock),
                    ),
                    Positioned(
                      bottom: 10,
                      child: smallCircle(Icons.currency_rupee),
                    ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(height: 12),

          // 🔹 Cards Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                infoCard(
                  icon: Icons.account_balance,
                  iconBg: Colors.orange.shade100,
                  text:
                  "Add your bank & record all your bank transactions.",
                ),
                SizedBox(height: 10),
                infoCard(
                  icon: Icons.link,
                  iconBg: Colors.green.shade100,
                  text:
                  "Get payments into your bank account via QR code.",
                ),
                SizedBox(height: 10),

                // 🔴 Video Card
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Container(
                        height: 50,
                        width: 70,
                        color: Colors.red,
                        child: Icon(Icons.play_arrow,
                            color: Colors.white),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text("How to add Bank Account?"),
                            SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  "Watch Video",
                                  style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.w500),
                                ),
                                SizedBox(width: 5),
                                Icon(Icons.arrow_forward,
                                    size: 16, color: Colors.red)
                              ],
                            )
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),

          Spacer(),

          // 🔴 Bottom Button
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AddBankAccountPage()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: StadiumBorder(),
                padding: EdgeInsets.symmetric(horizontal: 40, vertical: 14),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add, color: Colors.white),
                  SizedBox(width: 6),
                  Text(
                    "Add Bank",
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ],
              ),
            )

          ),
        ],
      ),
    );
  }

  // 🔹 Info Card Widget
  Widget infoCard({
    required IconData icon,
    required Color iconBg,
    required String text,
  }) {
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13),
            ),
          )
        ],
      ),
    );
  }

  // 🔹 Small Circle Icons
  Widget smallCircle(IconData icon) {
    return Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 16),
    );
  }
}