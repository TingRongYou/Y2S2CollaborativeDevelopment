import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // ✅ API Request
import 'game_strategy.dart';
import '../repositories/game_repository.dart';

// ✅ INTERNAL MODEL for this Game
class CurrencyRate {
  final String code;
  final String name;
  final String flag;
  double rateToMYR; // 1 Unit = ? MYR

  CurrencyRate({
    required this.code,
    required this.name,
    required this.flag,
    required this.rateToMYR,
  });
}

class CurrencyExchangeStrategy implements GameStrategy {
  final GameRepository repository;

  CurrencyExchangeStrategy(this.repository);

  @override
  String get title => "Currency Exchange";
  @override
  String get gameTypeKey => "currency_exchange";

  // ✅ SUPPORTED CURRENCIES (Static Data for Name & Flag)
  // We will update the 'rateToMYR' dynamically from the API.
  List<CurrencyRate> _currencies = [
    CurrencyRate(
      code: 'MYR',
      name: 'Malaysian Ringgit',
      flag: '🇲🇾',
      rateToMYR: 1.0,
    ),
    CurrencyRate(code: 'USD', name: 'US Dollar', flag: '🇺🇸', rateToMYR: 4.70),
    CurrencyRate(
      code: 'SGD',
      name: 'Singapore Dollar',
      flag: '🇸🇬',
      rateToMYR: 3.50,
    ),
    CurrencyRate(code: 'EUR', name: 'Euro', flag: '🇪🇺', rateToMYR: 5.10),
    CurrencyRate(
      code: 'GBP',
      name: 'British Pound',
      flag: '🇬🇧',
      rateToMYR: 5.95,
    ),
    CurrencyRate(
      code: 'JPY',
      name: 'Japanese Yen',
      flag: '🇯🇵',
      rateToMYR: 0.03,
    ),
    CurrencyRate(
      code: 'CNY',
      name: 'Chinese Yuan',
      flag: '🇨🇳',
      rateToMYR: 0.65,
    ),
    CurrencyRate(
      code: 'AUD',
      name: 'Australian Dollar',
      flag: '🇦🇺',
      rateToMYR: 3.05,
    ),
    CurrencyRate(
      code: 'IDR',
      name: 'Indonesian Rupiah',
      flag: '🇮🇩',
      rateToMYR: 0.0003,
    ),
    CurrencyRate(code: 'THB', name: 'Thai Baht', flag: '🇹🇭', rateToMYR: 0.13),
    CurrencyRate(
      code: 'KRW',
      name: 'South Korean Won',
      flag: '🇰🇷',
      rateToMYR: 0.0035,
    ),
    CurrencyRate(
      code: 'VND',
      name: 'Vietnamese Dong',
      flag: '🇻🇳',
      rateToMYR: 0.00019,
    ),
  ];

  @override
  Future<void> loadData() async {
    try {
      // ✅ 1. FETCH LIVE RATES (Base: MYR)
      // This is a free public API, no key required.
      final url = Uri.parse('https://api.exchangerate-api.com/v4/latest/MYR');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final Map<String, dynamic> rates = data['rates'];

        // ✅ 2. UPDATE OUR LIST
        // The API gives rates like: 1 MYR = 0.21 USD.
        // We want: 1 USD = ? MYR. So we calculate (1 / rate).
        for (var currency in _currencies) {
          if (currency.code == 'MYR') continue; // Skip Base

          if (rates.containsKey(currency.code)) {
            final rateFromMYR = rates[currency.code];
            // Convert to "How much MYR is 1 Unit of this currency?"
            currency.rateToMYR = 1.0 / rateFromMYR;
          }
        }
        print("✅ Live currency rates updated!");
      } else {
        print("⚠️ Failed to fetch rates: ${response.statusCode}");
      }
    } catch (e) {
      print("❌ Error fetching currency data: $e");
      // Fallback: The code will just use the hardcoded values defined above.
    }
  }

  @override
  Widget buildGameView(BuildContext context, Function(int) onGameEnd) {
    return _CurrencyGameView(currencies: _currencies, onGameEnd: onGameEnd);
  }
}

// =========================================================
// ✅ GAME UI
// =========================================================
class _CurrencyGameView extends StatefulWidget {
  final List<CurrencyRate> currencies;
  final Function(int) onGameEnd;

  const _CurrencyGameView({required this.currencies, required this.onGameEnd});

  @override
  State<_CurrencyGameView> createState() => _CurrencyGameViewState();
}

class _CurrencyGameViewState extends State<_CurrencyGameView> {
  late CurrencyRate _sourceCurrency;
  late CurrencyRate _targetCurrency;

  final TextEditingController _amountController = TextEditingController();
  double? _result;

  // Game Logic
  int _score = 0;
  int _conversionsCount = 0;

  @override
  void initState() {
    super.initState();
    // Default: MYR -> USD
    _sourceCurrency = widget.currencies.firstWhere((c) => c.code == 'MYR');
    _targetCurrency = widget.currencies.firstWhere((c) => c.code == 'USD');
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _convert() {
    // 1. Validate Input
    final text = _amountController.text.trim();
    if (text.isEmpty) {
      _showError("Please enter an amount");
      return;
    }

    final double? amount = double.tryParse(text);
    if (amount == null || amount <= 0) {
      _showError("Please enter a valid number");
      return;
    }

    // 2. Perform Calculation
    // Formula: (Amount * SourceRate) / TargetRate
    // Example: (100 USD * 4.7) / (1 MYR) = 470 MYR
    final double convertedValue =
        (amount * _sourceCurrency.rateToMYR) / _targetCurrency.rateToMYR;

    setState(() {
      _result = convertedValue;
      _score += 5; // Give points for practicing
      _conversionsCount++;
    });

    // 3. Close Keyboard
    FocusScope.of(context).unfocus();
  }

  void _swapCurrencies() {
    setState(() {
      final temp = _sourceCurrency;
      _sourceCurrency = _targetCurrency;
      _targetCurrency = temp;
      _result = null; // Reset result on swap
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade900,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          children: [
            // 🔹 Header Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.blue.shade100),
              ),
              child: const Row(
                children: [
                  Icon(Icons.currency_exchange, size: 40, color: Colors.blue),
                  SizedBox(width: 15),
                  Expanded(
                    child: Text(
                      "Real-Time Exchange Rates",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // 🔹 Input Amount
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                labelText: "Amount",
                prefixIcon: const Icon(Icons.attach_money),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 20),

            // 🔹 Currency Selectors Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // SOURCE
                Expanded(
                  child: _buildCurrencyDropdown(
                    selected: _sourceCurrency,
                    onChanged: (val) => setState(() => _sourceCurrency = val!),
                  ),
                ),

                // SWAP BUTTON
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: IconButton.filled(
                    onPressed: _swapCurrencies,
                    icon: const Icon(Icons.swap_horiz),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.blue.shade100,
                      foregroundColor: Colors.blue,
                    ),
                  ),
                ),

                // TARGET
                Expanded(
                  child: _buildCurrencyDropdown(
                    selected: _targetCurrency,
                    onChanged: (val) => setState(() => _targetCurrency = val!),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // 🔹 Convert Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 5,
                ),
                onPressed: _convert,
                child: const Text(
                  "Convert Now",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),

            // 🔹 Result Display
            if (_result != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.1),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Column(
                  children: [
                    Text(
                      "${_amountController.text} ${_sourceCurrency.code} =",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      "${_result!.toStringAsFixed(2)} ${_targetCurrency.code}",
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "1 ${_sourceCurrency.code} = ${(_sourceCurrency.rateToMYR / _targetCurrency.rateToMYR).toStringAsFixed(4)} ${_targetCurrency.code}",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ],
                ),
              ),

            // 🔹 Finish Button (appears after interaction)
            if (_conversionsCount > 0) ...[
              const SizedBox(height: 40),
              TextButton(
                onPressed: () => widget.onGameEnd(_score),
                child: const Text("Finish Activity"),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Helper Widget for Dropdown
  Widget _buildCurrencyDropdown({
    required CurrencyRate selected,
    required ValueChanged<CurrencyRate?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<CurrencyRate>(
          value: selected,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
          onChanged: onChanged,
          items: widget.currencies.map((currency) {
            return DropdownMenuItem(
              value: currency,
              child: Row(
                children: [
                  Text(currency.flag, style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 8),
                  Text(
                    currency.code,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
