import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class StockTab extends StatefulWidget {
  final TextEditingController openingStockController;
  final TextEditingController priceController;
  final TextEditingController minStockController;
  final TextEditingController locationController;
  final TextEditingController dateController;

  const StockTab({
    super.key,
    required this.openingStockController,
    required this.priceController,
    required this.minStockController,
    required this.locationController,
    required this.dateController,
  });

  @override
  State<StockTab> createState() => _StockTabState();
}

class _StockTabState extends State<StockTab> {
  @override
  void initState() {
    super.initState();

    /// default date
    if (widget.dateController.text.isEmpty) {
      widget.dateController.text =
          DateFormat('dd/MM/yyyy').format(DateTime.now());
    }
  }

  /// DATE PICKER
  Future<void> _selectDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        widget.dateController.text =
            DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [

        /// Opening Stock
        _field(
          "Opening Stock",
          "Ex: 300",
          controller: widget.openingStockController,
          keyboard: TextInputType.number,
        ),

        const SizedBox(height: 12),

        /// Row 1
        Row(
          children: [
            Expanded(
              child: _dateField("As of Date", widget.dateController),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _field(
                "At Price/Unit",
                "Ex: 2000",
                controller: widget.priceController,
                keyboard: TextInputType.number,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        /// Row 2
        Row(
          children: [
            Expanded(
              child: _field(
                "Min Stock Qty",
                "Ex: 5",
                controller: widget.minStockController,
                keyboard: TextInputType.number,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _field(
                "Item Location",
                "",
                controller: widget.locationController,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// COMMON FIELD
  Widget _field(String label, String hint,
      {required TextEditingController controller,
        TextInputType keyboard = TextInputType.text}) {
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade400),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboard,
        decoration: InputDecoration(
          border: InputBorder.none,
          labelText: label,
          hintText: hint,
          labelStyle: const TextStyle(color: Colors.grey),
        ),
      ),
    );
  }

  /// DATE FIELD
  Widget _dateField(String label, TextEditingController controller) {
    return GestureDetector(
      onTap: () => _selectDate(context),
      child: Container(
        height: 58,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade400),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                enabled: false,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  labelText: label,
                  labelStyle:
                  const TextStyle(color: Colors.grey),
                ),
              ),
            ),
            const Icon(Icons.calendar_today, size: 18),
          ],
        ),
      ),
    );
  }
}