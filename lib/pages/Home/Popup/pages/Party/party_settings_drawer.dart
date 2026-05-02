import 'package:flutter/material.dart';

class PartySettingsDrawer extends StatelessWidget {
  final bool showGSTIN;
  final bool showShipping;
  final bool showPrintShipping;
  final bool showGrouping;

  final bool showField1;
  final bool showField2;
  final bool showField3;
  final bool showDateField;

  final Function(bool) onGSTINChanged;
  final Function(bool) onShippingChanged;
  final Function(bool) onPrintShippingChanged;
  final Function(bool) onGroupingChanged;

  final Function(bool) onField1Changed;
  final Function(bool) onField2Changed;
  final Function(bool) onField3Changed;
  final Function(bool) onDateFieldChanged;

  const PartySettingsDrawer({
    super.key,
    required this.showGSTIN,
    required this.showShipping,
    required this.showPrintShipping,
    required this.showGrouping,
    required this.showField1,
    required this.showField2,
    required this.showField3,
    required this.showDateField,
    required this.onGSTINChanged,
    required this.onShippingChanged,
    required this.onPrintShippingChanged,
    required this.onGroupingChanged,
    required this.onField1Changed,
    required this.onField2Changed,
    required this.onField3Changed,
    required this.onDateFieldChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: MediaQuery.of(context).size.width * 0.85,
      child: SafeArea(
        child: Column(
          children: [

            /// HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Party Settings",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: Icon(Icons.close, size: 22),
                  )
                ],
              ),
            ),

            Divider(height: 1),

            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 12),
                children: [

                  /// SWITCHES
                  buildSwitchRow("GSTIN Number", showGSTIN, onGSTINChanged),
                  buildSwitchRow("Party Shipping Address", showShipping, onShippingChanged),
                  buildSwitchRow("Print Shipping Address", showPrintShipping, onPrintShippingChanged),

                  SizedBox(height: 6),
                  Divider(),

                  /// OTHERS LABEL
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      "OTHERS",
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                        letterSpacing: 1,
                      ),
                    ),
                  ),

                  buildSwitchRow("Party Grouping", showGrouping, onGroupingChanged),

                  /// EXPANSION
                  Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      title: Text(
                        "Party Additional Fields",
                        style: TextStyle(fontSize: 14),
                      ),
                      children: [

                        buildCheckRow("Additional Field 1", showField1, onField1Changed),
                        buildCheckRow("Additional Field 2", showField2, onField2Changed),
                        buildCheckRow("Additional Field 3", showField3, onField3Changed),
                        buildCheckRow("Date Field", showDateField, onDateFieldChanged),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            /// SAVE BUTTON (BOTTOM FIXED)
            Container(
              padding: EdgeInsets.all(12),
              width: double.infinity,
              child: SizedBox(
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF1976D2), // exact blue
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text(
                    "Save",
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  /// 🔵 CUSTOM SWITCH ROW (MATCH UI)
  Widget buildSwitchRow(String title, bool value, Function(bool) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 14, color: Colors.black),
                ),
                SizedBox(width: 6),
                Icon(Icons.info_outline, size: 14, color: Colors.grey),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Color(0xFF1976D2),
          ),
        ],
      ),
    );
  }

  /// ☑️ CUSTOM CHECKBOX ROW (MATCH UI)
  Widget buildCheckRow(String title, bool value, Function(bool) onChanged) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Checkbox(
              value: value,
              onChanged: (val) => onChanged(val!),
              activeColor: Color(0xFF1976D2),
            ),
            Text(
              title,
              style: TextStyle(fontSize: 14),
            )
          ],
        ),
      ),
    );
  }
}