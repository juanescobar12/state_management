import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const MortgageApp());
}

class MortgageApp extends StatelessWidget {
  const MortgageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mortgage Calculator',
      home: MortgageDisplayScreen(),
    );
  }
}

class Mortgage {
  double amount;
  int years;
  double rate;

  Mortgage({
    this.amount = 100000,
    this.years = 30,
    this.rate = 0.035,
  });

  double monthlyPayment() {
    double mRate = rate / 12;

    double temp = pow(
      (1 / (1 + mRate)),
      years * 12,
    ).toDouble();

    return amount * mRate / (1 - temp);
  }

  double totalPayment() {
    return monthlyPayment() * years * 12;
  }

  String formattedAmount() {
    return "\$${amount.toStringAsFixed(2)}";
  }

  String formattedRate() {
    return "${(rate * 100).toStringAsFixed(2)}%";
  }

  String formattedMonthlyPayment() {
    return "\$${monthlyPayment().toStringAsFixed(2)}";
  }

  String formattedTotalPayment() {
    return "\$${totalPayment().toStringAsFixed(2)}";
  }
}

// Screen 1

class MortgageDisplayScreen extends StatefulWidget {
  @override
  State<MortgageDisplayScreen> createState() =>
      _MortgageDisplayScreenState();
}

class _MortgageDisplayScreenState
    extends State<MortgageDisplayScreen> {
  Mortgage mortgage = Mortgage();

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

  Future<void> _modifyData() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            MortgageEditScreen(mortgage: mortgage),
      ),
    );

    if (result != null && result is Mortgage) {
      setState(() {
        mortgage = result;
      });
    }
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
            infoRow(
              "Interest Rate",
              mortgage.formattedRate(),
            ),

            const Divider(
              thickness: 3,
            ),

            infoRow(
              "Monthly Payment",
              mortgage.formattedMonthlyPayment(),
            ),

            infoRow(
              "Total Payment",
              mortgage.formattedTotalPayment(),
            ),

            CheckboxListTile(
              title: const Text(
                "Terms and Conditions",
              ),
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
  final Mortgage mortgage;

  const MortgageEditScreen({
    super.key,
    required this.mortgage,
  });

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

    amountController = TextEditingController(
      text: widget.mortgage.amount.toStringAsFixed(2),
    );

    selectedYears = widget.mortgage.years;
    selectedRate = widget.mortgage.rate;

    for (double i = 2.0; i <= 15.0; i += 0.25) {
      rates.add(
        double.parse(
          i.toStringAsFixed(2),
        ),
      );
    }
  }

  void done() {
    Mortgage updatedMortgage = Mortgage(
      amount:
      double.tryParse(amountController.text) ??
          100000,
      years: selectedYears,
      rate: selectedRate,
    );

    Navigator.pop(
      context,
      updatedMortgage,
    );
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