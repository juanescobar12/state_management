//https://github.com/juanescobar12/state_management
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MortgageProvider extends ChangeNotifier {
  double amount = 100000;
  int years = 30;
  double rate = 0.035;

  MortgageProvider() {
    loadData();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    amount = prefs.getDouble('amount') ?? 100000;
    years = prefs.getInt('years') ?? 30;
    rate = prefs.getDouble('rate') ?? 0.035;

    notifyListeners();
  }
  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setDouble('amount', amount);
    await prefs.setInt('years', years);
    await prefs.setDouble('rate', rate);
  }

  void updateMortgage({
    required double newAmount,
    required int newYears,
    required double newRate,
}) {
    amount = newAmount;
    years = newYears;
    rate = newRate;

    saveData();
    notifyListeners();
  }

  double monthlyPayment() {
    double mRate = rate / 12;

    double temp = pow((1/ (1 + mRate)), years * 12,).toDouble();

    return amount * mRate / (1 - temp);
  }

  double totalPayment() {
    return monthlyPayment() * years * 12;
  }

  String formattedAmount() =>
      "\$${amount.toStringAsFixed(2)}";

  String formattedRate() =>
      "${(rate * 100).toStringAsFixed(2)}%";

  String formattedMonthlyPayment() =>
      "\$${monthlyPayment().toStringAsFixed(2)}";

  String formattedTotalPayment() =>
      "\$${totalPayment().toStringAsFixed(2)}";
}

void main() {
  runApp(
    ChangeNotifierProvider(create: (_) => MortgageProvider(),
    child: const MortgageApp(),
    ),
  );
}

class MortgageApp extends StatelessWidget {
  const MortgageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mortgage Calculator',
      home: const MortgageDisplayScreen(),
    );
  }
}

// Screen 1

class MortgageDisplayScreen extends StatefulWidget {
  const MortgageDisplayScreen({super.key});

  @override
  State<MortgageDisplayScreen> createState() =>
      _MortgageDisplayScreenState();
}

class _MortgageDisplayScreenState
    extends State<MortgageDisplayScreen> {
  bool acceptedTerms = false;

  void _showTermsDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Terms and Conditions"),
          content: const Text(
            "By using this mortgage calculator, you agree that the results are estimates only.",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  void _modifyData() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const MortgageEditScreen(),
      ),
    );
  }

  Widget infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 22),
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 22),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mortgage = Provider.of<MortgageProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mortgage Calculator"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            infoRow("Amount", mortgage.formattedAmount()),
            infoRow("Years", mortgage.years.toString()),
            infoRow("Interest Rate", mortgage.formattedRate()),
            const Divider(thickness: 3),
            infoRow("Monthly Payment", mortgage.formattedMonthlyPayment()),
            infoRow("Total Payment", mortgage.formattedTotalPayment()),
            CheckboxListTile(
              title: const Text("Terms and Conditions"),
              value: acceptedTerms,
              onChanged: (value) {
                setState(() {
                  acceptedTerms = value ?? false;
                });

                if (acceptedTerms) {
                  _showTermsDialog();
                }
              },
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _modifyData,
              child: const Text("MODIFY DATA"),
            ),
          ],
        ),
      ),
    );
  }
}

//screen 2
class MortgageEditScreen extends StatefulWidget {
  const MortgageEditScreen({super.key});

  @override
  State<MortgageEditScreen> createState() =>
      _MortgageEditScreenState();
}

class _MortgageEditScreenState
    extends State<MortgageEditScreen> {
  late TextEditingController amountController;

  late int selectedYears;
  late double selectedRate;

  final List<double> rates = [];

  @override
  void initState() {
    super.initState();

    final mortgage =
      Provider.of<MortgageProvider>(
        context,
        listen: false,
      );

    amountController = TextEditingController(
      text: mortgage.amount.toStringAsFixed(2),
    );

    selectedYears = mortgage.years;
    selectedRate = mortgage.rate;

    for (double i = 2.0; i <= 15.0; i += 0.25) {
      rates.add(
        double.parse(
          i.toStringAsFixed(2),
        ),
      );
    }
  }

  void done() {
    Provider.of<MortgageProvider>(
      context,
      listen: false,
    ).updateMortgage(
        newAmount: double.tryParse(amountController.text) ?? 100000,
        newYears: selectedYears,
        newRate: selectedRate,
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mortgage Calculator"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                const SizedBox(
                  width: 100,
                  child: Text(
                    "Years",
                    style: TextStyle(fontSize: 20),
                  ),
                ),
                Radio<int>(
                  value: 10,
                  groupValue: selectedYears,
                  onChanged: (value) {
                    setState(() {
                      selectedYears = value!;
                    });
                  },
                ),
                const Text("10"),
                Radio<int>(
                  value: 15,
                  groupValue: selectedYears,
                  onChanged: (value) {
                    setState(() {
                      selectedYears = value!;
                    });
                  },
                ),
                const Text("15"),
                Radio<int>(
                  value: 30,
                  groupValue: selectedYears,
                  onChanged: (value) {
                    setState(() {
                      selectedYears = value!;
                    });
                  },
                ),
                const Text("30"),
              ],
            ),

            const SizedBox(height: 20),

            TextField(
              controller: amountController,
              keyboardType:
              const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: "Amount",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Interest Rate",
                style: TextStyle(fontSize: 20),
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: ListView.builder(
                itemCount: rates.length,
                itemBuilder: (context, index) {
                  double rate = rates[index];

                  return ListTile(
                    title: Text(
                      "${rate.toStringAsFixed(2)}%",
                    ),
                    trailing:
                    selectedRate ==
                        rate / 100
                        ? const Icon(
                      Icons.check,
                    )
                        : null,
                    onTap: () {
                      setState(() {
                        selectedRate = rate / 100;
                      });
                    },
                  );
                },
              ),
            ),

            ElevatedButton(
              onPressed: done,
              child: const Text("DONE"),
            ),
          ],
        ),
      ),
    );
  }
}