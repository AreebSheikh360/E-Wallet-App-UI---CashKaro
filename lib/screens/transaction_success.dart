import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'home_screen.dart'; // Import your home screen

class TransactionSuccessScreen extends StatelessWidget {
  final String recipient;
  final String amount;
  final String type; // "Friend" or "Bank"

  const TransactionSuccessScreen({
    super.key,
    required this.recipient,
    required this.amount,
    required this.type,
  });


  @override
  Widget build(BuildContext context) {
    final date = DateFormat('MMM dd, yyyy – hh:mm a').format(DateTime.now());
    
    // PKR FORMATTING - Yeh change kiya hai
    final formattedAmount = NumberFormat.currency(
      locale: 'ur_PK', // Pakistani locale
      symbol: '₨',     // Pakistani Rupee symbol
      decimalDigits: 2,
    ).format(double.tryParse(amount) ?? 0);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Transaction Successful"),
        backgroundColor: Colors.purple,
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 100),
              const SizedBox(height: 20),
              Text(
                "$formattedAmount Sent Successfully!", // PKR show hoga
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _buildRow("Type", type),
                    const Divider(),
                    _buildRow("Recipient", recipient),
                    const Divider(),
                    _buildRow("Amount", formattedAmount), // PKR show hoga
                    const Divider(),
                    _buildRow("Date", date),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const HomeScreen()),
                    (route) => false,
                  );
                },
                child: const Text(
                  "Back to Home",
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}