import 'package:flutter/material.dart';

class MembershipPage extends StatelessWidget {
  const MembershipPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Membership Packages"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            const Text(
              "FITNESS CENTER PRICE LIST",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            // ---------------- FITNESS -----------------
            _buildSectionTitle("Fitness Center"),
            _buildPriceTable([
              ["", "1 Month", "3 Months", "6 Months", "1 Year"],
              ["Internal - Student", "₺1250", "₺3875", "₺6375", "₺12000"],
              ["Internal - Staff", "₺1500", "₺4050", "₺7650", "₺14400"],
              ["External", "₺1800", "₺4860", "₺9180", "₺17280"],
            ]),

            const SizedBox(height: 20),

            // ---------------- FITNESS PT -----------------
            _buildSectionTitle("Fitness PT Sessions"),
            _buildPriceTable([
              ["", "10 Sessions", "20 Sessions"],
              ["Internal - Student", "₺5000", "₺9000"],
              ["Internal - Staff", "₺7000", "₺13000"],
              ["External", "₺8000", "₺15000"],
            ]),

            const SizedBox(height: 20),

            // ---------------- CROSSFIT -----------------
            _buildSectionTitle("CrossFit"),
            _buildPriceTable([
              ["", "1 Month", "3 Months", "6 Months"],
              ["Internal - Student/Staff", "₺2750", "₺7500", "₺13500"],
              ["External", "₺3250", "₺9000", "₺16500"],
            ]),

            const SizedBox(height: 20),

            // ---------------- CROSSFIT PT -----------------
            _buildSectionTitle("CrossFit PT Sessions"),
            _buildPriceTable([
              ["", "10 Sessions", "20 Sessions"],
              ["Internal - Student/Staff", "₺10000", "₺18000"],
              ["External", "₺12000", "₺21000"],
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: const TextStyle(
            fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueAccent),
      ),
    );
  }

  Widget _buildPriceTable(List<List<String>> data) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: Table(
        border: TableBorder.symmetric(
          inside: const BorderSide(color: Colors.grey, width: 0.3),
        ),
        columnWidths: const {0: FlexColumnWidth(2)},
        children: data.map((row) {
          bool isHeader = data.indexOf(row) == 0;
          return TableRow(
            decoration: BoxDecoration(
              color: isHeader ? Colors.blueGrey[50] : Colors.white,
            ),
            children: row.map((cell) {
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  cell,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
                    color: isHeader ? Colors.black87 : Colors.black,
                  ),
                ),
              );
            }).toList(),
          );
        }).toList(),
      ),
    );
  }
}
