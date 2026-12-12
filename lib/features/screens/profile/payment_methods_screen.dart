import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../theme.dart';

class _PayoutAccount {
  final String id;
  final String provider; // 'bKash' | 'Nagad' | 'Bank'
  final String accountNumber;
  final bool isDefault;

  const _PayoutAccount({
    required this.id,
    required this.provider,
    required this.accountNumber,
    this.isDefault = false,
  });

  _PayoutAccount copyWith({bool? isDefault}) {
    return _PayoutAccount(
      id: id,
      provider: provider,
      accountNumber: accountNumber,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  final List<_PayoutAccount> _accounts = [
    const _PayoutAccount(
      id: '1',
      provider: 'bKash',
      accountNumber: '01712-345678',
      isDefault: true,
    ),
  ];

  void _openAddMethodDialog() {
    final formKey = GlobalKey<FormState>();
    String selectedProvider = 'bKash';
    final accountCtrl = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text(
          "Add Payout Method",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: selectedProvider,
                decoration: const InputDecoration(
                  labelText: "Provider",
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'bKash', child: Text('bKash')),
                  DropdownMenuItem(value: 'Nagad', child: Text('Nagad')),
                  DropdownMenuItem(value: 'Bank', child: Text('Bank Account')),
                ],
                onChanged: (val) {
                  if (val != null) selectedProvider = val;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: accountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Account / Mobile Number",
                  hintText: "e.g., 017XXXXXXXX",
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  final v = val?.trim() ?? '';
                  if (v.isEmpty) return "Account number is required";
                  if (v.length < 8) return "Enter a valid account number";
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              if (!(formKey.currentState?.validate() ?? false)) return;
              setState(() {
                _accounts.add(
                  _PayoutAccount(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    provider: selectedProvider,
                    accountNumber: accountCtrl.text.trim(),
                    isDefault: _accounts.isEmpty,
                  ),
                );
              });
              Get.back();
              Get.snackbar(
                "Added",
                "$selectedProvider payout method added.",
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.green,
                colorText: Colors.white,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
            ),
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  void _setDefault(String id) {
    setState(() {
      for (var i = 0; i < _accounts.length; i++) {
        _accounts[i] = _accounts[i].copyWith(isDefault: _accounts[i].id == id);
      }
    });
  }

  void _removeAccount(String id) {
    setState(() {
      _accounts.removeWhere((a) => a.id == id);
      if (_accounts.isNotEmpty && !_accounts.any((a) => a.isDefault)) {
        _accounts[0] = _accounts[0].copyWith(isDefault: true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        title: const Text(
          "Payment Methods",
          style: TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Driver Payout Accounts",
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              "Select your default account for trip earnings withdrawals.",
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _accounts.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.account_balance_wallet_outlined,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            "No payout methods added yet.",
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      itemCount: _accounts.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final acc = _accounts[index];
                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: acc.isDefault
                                  ? AppColors.primaryBlue
                                  : Colors.grey.shade200,
                            ),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor:
                                    AppColors.primaryBlue.withValues(alpha: 0.1),
                                child: const Icon(
                                  Icons.account_balance_wallet,
                                  color: AppColors.primaryBlue,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          acc.provider,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                        if (acc.isDefault) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.green.shade50,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              "DEFAULT",
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.green.shade700,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      acc.accountNumber,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (!acc.isDefault)
                                TextButton(
                                  onPressed: () => _setDefault(acc.id),
                                  child: const Text("Set Default"),
                                ),
                              IconButton(
                                onPressed: () => _removeAccount(acc.id),
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _openAddMethodDialog,
                icon: const Icon(Icons.add),
                label: const Text(
                  "Add Payout Method",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
