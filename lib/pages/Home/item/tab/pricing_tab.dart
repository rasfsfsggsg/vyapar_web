import 'package:flutter/material.dart';

class PricingTab extends StatefulWidget {
  final TextEditingController salePriceController;
  final TextEditingController discountController;
  final TextEditingController wholesalePriceController;
  final TextEditingController minWholesaleQtyController;
  final TextEditingController purchasePriceController;

  final Function(bool) onWholesaleToggle;

  const PricingTab({
    super.key,
    required this.salePriceController,
    required this.discountController,
    required this.wholesalePriceController,
    required this.minWholesaleQtyController,
    required this.purchasePriceController,
    required this.onWholesaleToggle,
  });

  @override
  State<PricingTab> createState() => _PricingTabState();
}

class _PricingTabState extends State<PricingTab> {
  bool showWholesale = false;

  String saleTaxType = "Without Tax";
  String purchaseTaxType = "Without Tax";
  String wholesaleTaxType = "With Tax";

  String discountType = "Percentage";
  String taxRate = "None";

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        /// SALE PRICE
        _title("Sale Price"),
        _priceField(
          "Sale Price",
          widget.salePriceController,
          saleTaxType,
              (val) => setState(() => saleTaxType = val),
        ),

        const SizedBox(height: 10),

        _priceField(
          "Disc. On Sale Price",
          widget.discountController,
          discountType,
              (val) => setState(() => discountType = val),
        ),

        const SizedBox(height: 10),

        /// ADD WHOLESALE
        if (!showWholesale)
          GestureDetector(
            onTap: () {
              setState(() => showWholesale = true);
              widget.onWholesaleToggle(true);
            },
            child: Row(
              children: const [
                Icon(Icons.add, color: Colors.blue),
                SizedBox(width: 5),
                Text("Add Wholesale Price",
                    style: TextStyle(color: Colors.blue)),
              ],
            ),
          ),

        /// WHOLESALE
        if (showWholesale) ...[
          const SizedBox(height: 15),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Wholesale Price",
                  style: TextStyle(fontWeight: FontWeight.w500)),
              GestureDetector(
                onTap: () {
                  setState(() => showWholesale = false);
                  widget.onWholesaleToggle(false);
                },
                child: Row(
                  children: const [
                    Text("Remove", style: TextStyle(color: Colors.grey)),
                    SizedBox(width: 5),
                    Icon(Icons.remove_circle_outline, size: 18),
                  ],
                ),
              )
            ],
          ),

          const Divider(),

          _priceField(
            "Wholesale Price",
            widget.wholesalePriceController,
            wholesaleTaxType,
                (val) => setState(() => wholesaleTaxType = val),
          ),

          const SizedBox(height: 10),

          _inputBox("Min Wholesale Qty",
              controller: widget.minWholesaleQtyController),
        ],

        const SizedBox(height: 20),

        /// PURCHASE
        _title("Purchase Price"),
        _priceField(
          "Purchase Price",
          widget.purchasePriceController,
          purchaseTaxType,
              (val) => setState(() => purchaseTaxType = val),
        ),

        const SizedBox(height: 20),

        /// TAX
        _title("Taxes"),
        _dropdownBox("Tax Rate", taxRate,
            ["None", "GST 5%", "GST 12%", "GST 18%"], (val) {
              setState(() => taxRate = val);
            }),
      ],
    );
  }

  Widget _title(String text) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(text, style: const TextStyle(fontWeight: FontWeight.w500)),
        const Divider(),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _priceField(String hint, TextEditingController controller,
      String value, Function(String) onChanged) {
    return Container(
      height: 55,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8),
        color: Colors.white,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: hint,
              ),
            ),
          ),
          DropdownButton<String>(
            value: value,
            underline: const SizedBox(),
            items: _getDropdownItems(hint),
            onChanged: (val) {
              if (val != null) onChanged(val);
            },
          )
        ],
      ),
    );
  }

  Widget _inputBox(String hint,
      {required TextEditingController controller}) {
    return Container(
      height: 55,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8),
        color: Colors.white,
      ),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint,
        ),
      ),
    );
  }

  Widget _dropdownBox(String title, String value, List<String> items,
      Function(String) onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8),
        color: Colors.white,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.grey)),
          DropdownButton<String>(
            value: value,
            underline: const SizedBox(),
            items: items
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: (val) {
              if (val != null) onChanged(val);
            },
          ),
        ],
      ),
    );
  }

  List<DropdownMenuItem<String>> _getDropdownItems(String hint) {
    List<String> list = [];

    if (hint.contains("Disc")) {
      list = ["Percentage", "Amount"];
    } else {
      list = ["Without Tax", "With Tax"];
    }

    return list
        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
        .toList();
  }
}