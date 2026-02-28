import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/transaction_model.dart';
import '../helpers/db_helper.dart';

class PaymentFlow extends StatefulWidget {
  final String app;
  const PaymentFlow({super.key, required this.app});

  @override
  State<PaymentFlow> createState() => _PaymentFlowState();
}

class _PaymentFlowState extends State<PaymentFlow> {
  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final receiverCtrl = TextEditingController();
  final amountCtrl = TextEditingController();

  final cardNumberCtrl = TextEditingController();
  final cardNameCtrl = TextEditingController();
  final cardExpiryMonthCtrl = TextEditingController();
  final cardExpiryYearCtrl = TextEditingController();
  final cardCvvCtrl = TextEditingController();

  final AudioPlayer _player = AudioPlayer();

  String _selectedMethod = 'upi'; // upi | card | netbanking
  String? _selectedBank;          // for net banking
  bool _isPaying = false;

  /* ---------------- LAUNCH  UPI ---------------- */
  Future<void> launchUpiPayment() async {
    if (nameCtrl.text.isEmpty ||
        phoneCtrl.text.isEmpty ||
        amountCtrl.text.isEmpty ||
        receiverCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all required details.")),
      );
      return;
    }

    final uri = Uri.parse(
      "upi://pay?pa=${receiverCtrl.text}"
          "&pn=${Uri.encodeComponent(nameCtrl.text)}"
          "&am=${amountCtrl.text}"
          "&cu=INR",
    );

    setState(() => _isPaying = true);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      Future.delayed(const Duration(seconds: 3), paymentSuccess);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No UPI app installed.")),
      );
      setState(() => _isPaying = false);
    }
  }

  /* ---------------- PAYMENT SUCCESS ---------------- */
  void paymentSuccess() async {
    final txn = TransactionModel(
      txnId: "TXN${DateTime.now().millisecondsSinceEpoch}",
      senderName: nameCtrl.text,
      phone: phoneCtrl.text,
      receiver: receiverCtrl.text,
      amount: amountCtrl.text,
      app: widget.app,
      time: DateTime.now(),
    );

    DBHelper.save(txn);

    await _player.play(AssetSource('sounds/success.mp3'));

    if (!mounted) return;

    setState(() => _isPaying = false);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Payment Successful"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.verified, color: Colors.green, size: 64),
            const SizedBox(height: 12),
            Text(
              "₹${amountCtrl.text}",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 8),
            Text("Paid via ${widget.app}"),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.popUntil(context, (route) => route.isFirst),
            child: const Text("OK"),
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    phoneCtrl.dispose();
    receiverCtrl.dispose();
    amountCtrl.dispose();
    cardNumberCtrl.dispose();
    cardNameCtrl.dispose();
    cardExpiryMonthCtrl.dispose();
    cardExpiryYearCtrl.dispose();
    cardCvvCtrl.dispose();
    super.dispose();
  }

  // ---------------- HANDLE PAY BUTTON ----------------
  void _handlePay() {
    if (_selectedMethod == "upi") {
      launchUpiPayment();
    } else if (_selectedMethod == "netbanking") {
      if (_selectedBank == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please select a bank.")),
        );
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Net banking via $_selectedBank coming soon."),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Only UPI is wired to payment now."),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final amountText =
    amountCtrl.text.isEmpty ? "Enter amount" : "Pay ₹${amountCtrl.text}";

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("Tidy Life Corp"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Amount + basic details section
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Amount to pay",
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: amountCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            prefixText: "₹ ",
                            hintText: "Enter amount",
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: nameCtrl,
                          decoration: const InputDecoration(
                            labelText: "Your name",
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: "Phone number",
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: receiverCtrl,
                          decoration: const InputDecoration(
                            labelText: "Receiver UPI ID",
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Payment methods section
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      children: [
                        _methodTile(
                          title: "UPI ID",
                          subtitle: "PhonePe, GPay, Paytm, BHIM & more",
                          icon: Icons.account_balance_wallet_outlined,
                          value: "upi",
                        ),
                        const Divider(height: 1),
                        _methodTile(
                          title: "Card",
                          subtitle: "Visa, Mastercard, RuPay & more",
                          icon: Icons.credit_card,
                          value: "card",
                        ),
                        if (_selectedMethod == "card") _cardForm(),
                        const Divider(height: 1),
                        _methodTile(
                          title: "Net Banking",
                          subtitle: "Choose your bank to complete payment",
                          icon: Icons.account_balance,
                          value: "netbanking",
                        ),
                        if (_selectedMethod == "netbanking") _netBankingMenu(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom Pay bar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            color: Colors.white,
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lightBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                onPressed: _isPaying ? null : _handlePay,
                child: _isPaying
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : Text(
                  amountText,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Radio row for each method
  Widget _methodTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required String value,
  }) {
    final selected = _selectedMethod == value;
    return ListTile(
      leading: Icon(
        icon,
        color: selected ? Colors.deepPurple : Colors.grey.shade800,
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
      ),
      trailing: Radio<String>(
        value: value,
        groupValue: _selectedMethod,
        onChanged: (v) => setState(() => _selectedMethod = v!),
      ),
      onTap: () => setState(() => _selectedMethod = value),
    );
  }

  // Simple card form block (visual only)
  Widget _cardForm() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        margin: const EdgeInsets.only(top: 8, bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF7F0FF),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            TextField(
              controller: cardNumberCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Card number",
                isDense: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: cardNameCtrl,
              decoration: const InputDecoration(
                labelText: "Name on card",
                isDense: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: cardExpiryMonthCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "MM",
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: cardExpiryYearCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "YY",
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: cardCvvCtrl,
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: "CVV",
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Net banking menu with 4 bank choices
  Widget _netBankingMenu() {
    final banks = ["SBI", "HDFC Bank", "CANARA Bank", "Axis Bank"];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          const Text(
            "Popular banks",
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: banks.map((b) {
              final selected = _selectedBank == b;
              return ChoiceChip(
                selected: selected,
                label: Text(b),
                labelStyle: TextStyle(
                  color: selected ? Colors.white : Colors.black87,
                ),
                selectedColor: Colors.deepPurple,
                onSelected: (_) {
                  setState(() {
                    _selectedBank = b;
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
