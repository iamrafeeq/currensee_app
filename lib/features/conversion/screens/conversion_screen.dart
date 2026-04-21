import 'dart:async';
import 'package:flutter/material.dart';
import 'package:currency_picker/currency_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/exchange_service.dart';

class ConversionScreen extends StatefulWidget {
  const ConversionScreen({super.key});

  @override
  State<ConversionScreen> createState() => _ConversionScreenState();
}

class _ConversionScreenState extends State<ConversionScreen> {
  final ExchangeService _exchangeService = ExchangeService();
  final TextEditingController _amountController = TextEditingController();
  Timer? _saveTimer; // ← timer variable

  Currency? _baseCurrency;
  Currency? _targetCurrency;

  bool _isLoading = false;
  String _resultAmount = '';
  double _exchangeRate = 0;
  String _errorMessage = '';
  String _liveRate = '';
  bool _isFetchingRate = false;

  @override
  void initState() {
    super.initState();
    _loadDefaultCurrency();
    _amountController.addListener(_autoConvert);
  }

  // ── Load user preference from Firestore ───────────────
  Future<void> _loadDefaultCurrency() async {
    final currencies = CurrencyService().getAll();

    // Default fallback for everyone
    _baseCurrency = currencies.firstWhere((c) => c.code == 'USD');
    _targetCurrency = currencies.firstWhere((c) => c.code == 'PKR');

    // If user is logged in — read their preference
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (doc.exists) {
          final defaultCode = doc.data()?['defaultCurrency'];
          if (defaultCode != null) {
            final defaultCurrency = currencies.firstWhere(
              (c) => c.code == defaultCode,
              orElse: () => currencies.firstWhere((c) => c.code == 'USD'),
            );
            setState(() => _baseCurrency = defaultCurrency);
          }
        }
      } catch (e) {
        print('Preference load error: $e');
      }
    }

    // Fetch live rate after setting currencies
    _fetchLiveRate();
  }

  @override
  void dispose() {
    _saveTimer?.cancel(); // ← cancel timer
    _amountController.removeListener(_autoConvert);
    _amountController.dispose();
    super.dispose();
  }

  // ── Swap ─────────────────────────────────────────────
  void _swapCurrencies() {
    setState(() {
      final temp = _baseCurrency;
      _baseCurrency = _targetCurrency;
      _targetCurrency = temp;
      _resultAmount = '';
      _exchangeRate = 0;
      _errorMessage = '';
    });
    _fetchLiveRate();
  }

  // ── Fetch live rate ───────────────────────────────────
  Future<void> _fetchLiveRate() async {
    if (_baseCurrency == null || _targetCurrency == null) return;
    if (_baseCurrency!.code == _targetCurrency!.code) {
      setState(() => _liveRate = '');
      return;
    }

    setState(() {
      _isFetchingRate = true;
      _liveRate = '';
      _resultAmount = '';
      _exchangeRate = 0;
    });

    final rate = await _exchangeService.getExchangeRate(
      from: _baseCurrency!.code,
      to: _targetCurrency!.code,
    );

    setState(() {
      _isFetchingRate = false;
      if (rate != null) {
        _exchangeRate = rate;
        _liveRate = '1 ${_baseCurrency!.code} = $rate ${_targetCurrency!.code}';
        _autoConvert();
      } else {
        _liveRate = 'Could not fetch rate';
      }
    });
  }

  // ── Save to Firestore ─────────────────────────────────
  Future<void> _saveToHistory({
    required String from,
    required String to,
    required double amount,
    required double result,
    required double rate,
  }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      await FirebaseFirestore.instance.collection('conversions').add({
        'uid': user.uid,
        'from': from,
        'to': to,
        'amount': amount,
        'result': result,
        'rate': rate,
        'date': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('History save error: $e');
    }
  }

  // ── Auto convert ──────────────────────────────────────
  void _autoConvert() {
    final amountText = _amountController.text.trim();

    if (amountText.isEmpty) {
      setState(() {
        _resultAmount = '';
        _errorMessage = '';
      });
      return;
    }

    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      setState(() => _errorMessage = 'Enter a valid amount.');
      return;
    }

    if (_baseCurrency?.code == _targetCurrency?.code) {
      setState(() => _errorMessage = 'Select different currencies.');
      return;
    }

    if (_exchangeRate <= 0) return;

    final result = amount * _exchangeRate;
    setState(() {
      _resultAmount = result.toStringAsFixed(2);
      _errorMessage = '';
    });

    // ── Cancel previous timer and start new one ──────────
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(seconds: 1), () {
      _saveToHistory(
        from: _baseCurrency!.code,
        to: _targetCurrency!.code,
        amount: amount,
        result: result,
        rate: _exchangeRate,
      );
    });
  }

  // ── Open currency picker ──────────────────────────────
  void _openCurrencyPicker({required bool isBase}) {
    showCurrencyPicker(
      context: context,
      showFlag: true,
      showCurrencyName: true,
      showCurrencyCode: true,
      onSelect: (Currency currency) {
        setState(() {
          if (isBase) {
            _baseCurrency = currency;
          } else {
            _targetCurrency = currency;
          }
          _resultAmount = '';
          _exchangeRate = 0;
          _errorMessage = '';
        });
        _fetchLiveRate();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),

                  const Text(
                    'Convert Currency',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    // ← no color = inherits from theme automatically
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Type amount — result updates instantly',
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),

                  const SizedBox(height: 24),

                  // ── Main card ────────────────────────
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        // color: const Color(0xFF1A73E8).withOpacity(1),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── From block ────────────────────────────────────
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF1A73E8).withOpacity(0.6),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Text(
                                'FROM',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1A73E8),
                                  letterSpacing: 1,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildCurrencySelector(
                                  currency: _baseCurrency,
                                  onTap: () =>
                                      _openCurrencyPicker(isBase: true),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // ── Swap button ───────────────────────────────────
                        Center(
                          child: GestureDetector(
                            onTap: _swapCurrencies,
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(
                                    0xFF1A73E8,
                                  ).withOpacity(0.6),
                                  width: 1.5,
                                ),
                              ),
                              child: const Icon(
                                Icons.swap_vert,
                                color: Color(0xFF1A73E8),
                                size: 20,
                              ),
                            ),
                          ),
                        ),

                        // ── To block ──────────────────────────────────────
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF1A73E8).withOpacity(0.6),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Text(
                                'TO',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1A73E8),
                                  letterSpacing: 1,
                                ),
                              ),
                              const SizedBox(width: 22),
                              Expanded(
                                child: _buildCurrencySelector(
                                  currency: _targetCurrency,
                                  onTap: () =>
                                      _openCurrencyPicker(isBase: false),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 10),

                        // ── Live rate ─────────────────────────────────────
                        if (_isFetchingRate)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: Colors.grey.withOpacity(0.6),
                                width: 1,
                              ),
                            ),
                            child: const Row(
                              children: [
                                SizedBox(
                                  height: 11,
                                  width: 11,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF1A73E8),
                                  ),
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Fetching live rate...',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),

                        if (!_isFetchingRate && _liveRate.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(0xFF1A73E8).withOpacity(0.6),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.trending_up,
                                  color: Color(0xFF4DB6A4),
                                  size: 15,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _liveRate,
                                  style: const TextStyle(
                                    color: Color(0xFF4DB6A4),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),

                        const SizedBox(height: 10),

                        // ── Amount block ──────────────────────────────────
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF1A73E8).withOpacity(0.6),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Text(
                                'AMOUNT',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey,
                                  letterSpacing: 1,
                                ),
                              ),


                              const SizedBox(width: 8),

                              Expanded(
                                child: TextFormField(
                                  controller: _amountController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: '0.00',
                                    hintStyle: TextStyle(
                                      color: Colors.grey.withOpacity(0.6),
                                      fontSize: 16,
                                    ),

                                    // the doller sign that disply  with amout
                                    //
                                    //
                                    // prefixIcon: const Icon(
                                    //   Icons.attach_money,
                                    //   color: Color(0xFF4DB6A4),
                                    //   size: 20,
                                    // ),
                                    //


                                    filled: false,
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Error
                  if (_errorMessage.isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.red.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage,
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  if (_errorMessage.isNotEmpty) const SizedBox(height: 12),

                  // Result card
                  if (_resultAmount.isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4DB6A4).withOpacity(0.08),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF4DB6A4).withOpacity(0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: Text(
                                  _resultAmount,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Text(
                                _targetCurrency?.code ?? '',
                                style: const TextStyle(
                                  color: Color(0xFF4DB6A4),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Currency selector ─────────────────────────────────
  Widget _buildCurrencySelector({
    required Currency? currency,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor, // ← fixed
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: const Color(0xFF1A73E8).withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            if (currency != null)
              Text(currency.flag ?? '', style: const TextStyle(fontSize: 13)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (currency != null)
                    Text(
                      currency.name,
                      style: TextStyle(
                        color: Theme.of(
                          context,
                        ).textTheme.bodySmall?.color, // ← fixed
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down,
              color: Color(0xFF1A73E8), // ← matches app blue
            ),
          ],
        ),
      ),
    );
  }

  // ── Label ─────────────────────────────────────────────
  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }
}
