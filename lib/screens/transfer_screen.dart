import 'package:flutter/material.dart';
import 'transfer_to_friend.dart';
import 'transfer_to_bank.dart';
import 'login_screen.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen>
    with SingleTickerProviderStateMixin {
  static const Color purple = Colors.purple;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  final List<Map<String, dynamic>> latestTransfers = [
    {"name": "Ali Khan", "amount": 2500, "date": "Aug 9, 2025"},
    {"name": "Sara Ahmed", "amount": 4200, "date": "Aug 8, 2025"},
    {"name": "Usman Ali", "amount": 1800, "date": "Aug 7, 2025"},
    {"name": "Hina Malik", "amount": 3500, "date": "Aug 6, 2025"},
    {"name": "Ahmed Raza", "amount": 1200, "date": "Aug 5, 2025"},
    {"name": "Ayesha Noor", "amount": 900, "date": "Aug 4, 2025"},
  ];

  String searchQuery = "";
  String sortOption = "None";

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(_fadeController);
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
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
  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> filteredList = latestTransfers
        .where((item) =>
            item['name'].toString().toLowerCase().contains(searchQuery) ||
            item['amount'].toString().contains(searchQuery))
        .toList();

    if (sortOption == "Amount") {
      filteredList.sort((a, b) => b['amount'].compareTo(a['amount']));
    } else if (sortOption == "Date") {
      filteredList.sort((a, b) =>
          b['date'].toString().compareTo(a['date'].toString()));
    }

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: purple,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: Row(
            children: const [
              Icon(Icons.account_balance_wallet,
                  color: Colors.white, size: 28),
              SizedBox(width: 8),
              Text("CashKaro",
                  style:
                      TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        backgroundColor: Colors.grey[100],
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Top options
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  const TransferToFriendScreen()),
                        );
                      },
                      child: _buildOptionBox(Icons.person, "To Friend"),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  const TransferToBankScreen()),
                        );
                      },
                      child: _buildOptionBox(Icons.account_balance, "To Bank"),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              // Search + Sort
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: "Search transfers...",
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (val) {
                        setState(() {
                          searchQuery = val.toLowerCase();
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  DropdownButton<String>(
                    value: sortOption,
                    underline: const SizedBox(),
                    items: const [
                      DropdownMenuItem(value: "None", child: Text("None")),
                      DropdownMenuItem(value: "Amount", child: Text("Amount")),
                      DropdownMenuItem(value: "Date", child: Text("Date")),
                    ],
                    onChanged: (value) {
                      setState(() {
                        sortOption = value!;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 22),
              // Transfers List
              Expanded(
                child: ListView.separated(
                  itemCount: filteredList.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = filteredList[index];
                    final name = item['name'] ?? '';
                    final amount = item['amount'] ?? 0;
                    final date = item['date'] ?? '';
                    final firstLetter =
                        name.isNotEmpty ? name[0].toUpperCase() : '?';

                    return ListTile(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                TransferToFriendScreen(prefillName: name),
                          ),
                        );
                      },
                      leading: CircleAvatar(
                        backgroundColor: Colors.purple.shade300,
                        child: Text(firstLetter,
                            style: const TextStyle(color: Colors.white)),
                      ),
                      title: Text(name,
                          style:
                              const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(date),
                      trailing: Text("Rs $amount",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, color: Colors.green)),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionBox(IconData icon, String title) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 36, color: Colors.purple),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
