import 'package:flutter/material.dart';
import 'more_option/invite_party_screen.dart';
import 'more_option/partywise_pnl_screen.dart';
import 'more_option/all_parties_report_screen.dart';
import 'more_option/reminder_settings_screen.dart';
import 'more_option/whatsapp_marketing_screen.dart';
import 'more_option/import_party_screen.dart';
class MoreOptionsPopup extends StatelessWidget {
  const MoreOptionsPopup({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          /// Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "More Options",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              )
            ],
          ),

          const SizedBox(height: 10),

          /// Grid Options
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              PopupItem(
                icon: Icons.share,
                text: "Invite Party",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const InvitePartyScreen()),
                  );
                },
              ),
              PopupItem(
                icon: Icons.bar_chart,
                text: "Partywise PnL",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PartywisePnLScreen()),
                  );
                },
              ),
              PopupItem(
                icon: Icons.receipt_long,
                text: "All Parties Report",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AllPartiesReportScreen()),
                  );
                },
              ),
              PopupItem(
                icon: Icons.notifications,
                text: "Reminder Settings",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ReminderSettingsScreen()),
                  );
                },
              ),
              PopupItem(
                icon: Icons.call,
                text: "WhatsApp Marketing",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const WhatsAppMarketingScreen()),
                  );
                },
              ),
              PopupItem(
                icon: Icons.upload_file,
                text: "Import Party",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ImportPartyScreen()),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PopupItem extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;

  const PopupItem({
    super.key,
    required this.icon,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.blue),
          ),
          const SizedBox(height: 6),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}