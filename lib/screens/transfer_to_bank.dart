// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'login_screen.dart';
import 'transaction_success.dart';
import 'home_screen.dart';

class TransferToBankScreen extends StatefulWidget {
  const TransferToBankScreen({super.key});

  @override
  State<TransferToBankScreen> createState() => _TransferToBankScreenState();
}

class _TransferToBankScreenState extends State<TransferToBankScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = "";

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  final List<Map<String, String>> _allBanks = [
    {"name": "HBL (Habib Bank Limited)", "domain": "hbl.com"},
    {"name": "UBL (United Bank Limited)", "domain": "ubl.com.pk"},
    {"name": "Meezan Bank", "domain": "meezanbank.com"},
    {"name": "MCB Bank", "domain": "mcb.com.pk"},
    {"name": "Allied Bank", "domain": "abl.com"},
    {"name": "Bank Alfalah", "domain": "bankalfalah.com"},
    {"name": "Standard Chartered Bank", "domain": "sc.com"},
    {"name": "Faysal Bank", "domain": "faysalbank.com"},
    {"name": "Bank of Punjab", "domain": "bop.com.pk"},
    {"name": "Askari Bank", "domain": "askaribank.com.pk"},
    {"name": "Sindh Bank", "domain": "sindhbank.com"},
    {"name": "Dubai Islamic Bank", "domain": "dibpak.com"},
    {"name": "Soneri Bank", "domain": "soneribank.com"},
    {"name": "Habib Metropolitan Bank", "domain": "hmb.com.pk"},
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  String _logoUrl(String domain) {
    final cleanDomain = domain.replaceAll(RegExp(r"https?://(www\.)?"), "");
    return "https://logo.clearbit.com/$cleanDomain";
  }

  String _initialsFromName(String name) {
    final parts = name.split(" ").where((p) => p.trim().isNotEmpty).toList();
    if (parts.isEmpty) return "?";
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

    void logout() {
    _fadeController.forward();

    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(color: Colors.purple),
        ),
      );

      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;
        Navigator.pop(context); // Remove loading spinner
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 500),
            pageBuilder: (_, _, _) => const LoginScreen(),
            transitionsBuilder: (_, animation, _, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      });
    });
  }

  void _navigateToAccountNumberScreen(String bankName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AccountNumberScreen(bankName: bankName),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final banks = _allBanks.where((b) {
      if (_query.isEmpty) return true;
      final n = (b["name"] ?? "").toLowerCase();
      final d = (b["domain"] ?? "").toLowerCase();
      return n.contains(_query) || d.contains(_query);
    }).toList();

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          backgroundColor: Colors.purple,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: Row(
            children: const [
              Icon(Icons.account_balance_wallet, color: Colors.white, size: 28),
              SizedBox(width: 8),
              Text("CashKaro",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        body: Column(
          children: [
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: "Search bank...",
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                ),
                onChanged: (val) => setState(() => _query = val.toLowerCase()),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: banks.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final bank = banks[index];
                  final name = bank["name"] ?? "Bank";
                  final domain = bank["domain"] ?? "";
                  final initials = _initialsFromName(name);

                  return Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      leading: _LogoAvatar(
                        imageUrl: _logoUrl(domain),
                        fallbackText: initials,
                      ),
                      title: Text(name,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle:
                          Text(domain, style: const TextStyle(fontSize: 12)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        _navigateToAccountNumberScreen(name);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Account Number Entry Screen
class AccountNumberScreen extends StatefulWidget {
  final String bankName;

  const AccountNumberScreen({super.key, required this.bankName});

  @override
  State<AccountNumberScreen> createState() => _AccountNumberScreenState();
}

class _AccountNumberScreenState extends State<AccountNumberScreen> {
  final TextEditingController _accountNumberController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _accountNumberController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _proceedToPayment() {
    if (_formKey.currentState!.validate()) {
      // Show processing dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text("Processing payment..."),
            ],
          ),
        ),
      );

      // Simulate payment processing
      Future.delayed(const Duration(seconds: 2), () {
        Navigator.pop(context); // Close processing dialog
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => TransactionSuccessScreen(
              recipient: widget.bankName,
              amount: _amountController.text,
              type: "Bank",
            ),
          ),
        );
      });
    }
  }

  String? _validateAccountNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Account number is required';
    }
    if (value.length < 10 || !RegExp(r'^[0-9]+$').hasMatch(value)) {
      return 'Enter a valid account number';
    }
    return null;
  }

  String? _validateAmount(String? value) {
    if (value == null || value.isEmpty) {
      return 'Amount is required';
    }
    if (double.tryParse(value) == null || double.parse(value) <= 0) {
      return 'Enter a valid amount';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Transfer to ${widget.bankName}"),
        backgroundColor: Colors.purple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Transfer to ${widget.bankName}",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _accountNumberController,
                decoration: const InputDecoration(
                  labelText: "Account Number",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.credit_card),
                ),
                keyboardType: TextInputType.number,
                validator: _validateAccountNumber,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: "Amount (PKR)",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.currency_rupee),
                ),
                keyboardType: TextInputType.number,
                validator: _validateAmount,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _proceedToPayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text("Transfer Now"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Transaction Success Screen with PKR
class TransactionSuccessScreen extends StatelessWidget {
  final String recipient;
  final String amount;
  final String type;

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

class _LogoAvatar extends StatelessWidget {
  final String imageUrl;
  final String fallbackText;
  const _LogoAvatar(
      {required this.imageUrl, required this.fallbackText});

  @override
  Widget build(BuildContext context) {
    final radius = 22.0;
    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.white,
      child: ClipOval(
        child: Image.network(
          imageUrl,
          height: radius * 2,
          width: radius * 2,
          fit: BoxFit.contain,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return Center(
              child: SizedBox(
                height: 16,
                width: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  value: progress.expectedTotalBytes != null
                      ? progress.cumulativeBytesLoaded /
                          (progress.expectedTotalBytes ?? 1)
                      : null,
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.purple.shade50,
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(fallbackText,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 12)),
                  const SizedBox(width: 4),
                  const Icon(Icons.account_balance, size: 14),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}