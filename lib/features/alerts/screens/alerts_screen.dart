import 'package:flutter/material.dart';
import 'package:currency_picker/currency_picker.dart';
import '../services/alert_service.dart';
import '../../home/services/chart_service.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {

  final AlertService _alertService = AlertService();
  final ChartService _chartService = ChartService();

  @override
  void initState() {
    super.initState();
    _alertService.initNotifications();
    _alertService.checkAlerts();
  }

  // ── Show add alert bottom sheet ───────────────────────
  void _showAddAlertSheet() {
    Currency? fromCurrency;
    Currency? toCurrency;
    final rateController = TextEditingController();
    String condition = 'above';
    double? currentRate;
    bool isLoadingRate = false;

    final currencies = CurrencyService().getAll();
    fromCurrency = currencies.firstWhere((c) => c.code == 'USD');
    toCurrency = currencies.firstWhere((c) => c.code == 'PKR');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {

            Future<void> loadRate() async {
              if (fromCurrency == null || toCurrency == null) return;
              setSheetState(() => isLoadingRate = true);
              final data = await _chartService.getWeeklyRates(
                from: fromCurrency!.code,
                to: toCurrency!.code,
              );
              if (data.isNotEmpty) {
                setSheetState(() {
                  currentRate = data.last.rate;
                  isLoadingRate = false;
                });
              }
            }

            if (currentRate == null && !isLoadingRate) {
              loadRate();
            }

            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
                // ── Top sheet border ───────────────────────────
                border: Border.all(
                  color: const Color(0xFF1A73E8).withOpacity(1),
                  width: 1,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // ── Handle bar ─────────────────────────────
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ── Title ──────────────────────────────────
                    const Text(
                      'Set Rate Alert',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ── Currency pair row ──────────────────────
                    Row(
                      children: [

                        // From selector
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              showCurrencyPicker(
                                context: context,
                                showFlag: true,
                                showCurrencyName: true,
                                showCurrencyCode: true,
                                onSelect: (Currency c) {
                                  setSheetState(() {
                                    fromCurrency = c;
                                    currentRate = null;
                                  });
                                  loadRate();
                                },
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(context).scaffoldBackgroundColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFF1A73E8).withOpacity(0.6), // ← blue border
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    fromCurrency?.flag ?? '🌍',
                                    style: const TextStyle(fontSize: 20),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // Text(
                                        //   fromCurrency?.code ?? 'USD',
                                        //   style: const TextStyle(
                                        //     fontWeight: FontWeight.bold,
                                        //     fontSize: 15,
                                        //   ),
                                        // ),
                                        Text(
                                          fromCurrency?.name ?? '',
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 10,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.keyboard_arrow_down,
                                    color: Color(0xFF1A73E8), // ← fixed blue
                                    size: 18,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        // Arrow
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Icon(
                            Icons.arrow_forward,
                            color: Color(0xFF1A73E8), // ← fixed blue
                          ),
                        ),

                        // To selector
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              showCurrencyPicker(
                                context: context,
                                showFlag: true,
                                showCurrencyName: true,
                                showCurrencyCode: true,
                                onSelect: (Currency c) {
                                  setSheetState(() {
                                    toCurrency = c;
                                    currentRate = null;
                                  });
                                  loadRate();
                                },
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(context).scaffoldBackgroundColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFF1A73E8).withOpacity(0.6), // ← blue border
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    toCurrency?.flag ?? '🌍',
                                    style: const TextStyle(fontSize: 20),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // Text(
                                        //   toCurrency?.code ?? 'PKR',
                                        //   style: const TextStyle(
                                        //     fontWeight: FontWeight.bold,
                                        //     fontSize: 15,
                                        //   ),
                                        // ),
                                        Text(
                                          toCurrency?.name ?? '',
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 10,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.keyboard_arrow_down,
                                    color: Color(0xFF1A73E8), // ← fixed blue
                                    size: 18,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // ── Current rate info ──────────────────────
                    if (isLoadingRate)
                      const Center(
                        child: SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF1A73E8), // ← fixed blue
                          ),
                        ),
                      )
                    else if (currentRate != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A73E8).withOpacity(0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFF1A73E8).withOpacity(0.3), // ← border
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline,
                              color: Color(0xFF1A73E8), // ← fixed blue
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Current: 1 ${fromCurrency?.code} = $currentRate ${toCurrency?.code}',
                              style: const TextStyle(
                                color: Color(0xFF1A73E8),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 16),

                    // ── Condition selector ─────────────────────
                    const Text(
                      'Alert me when rate is:',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [

                        // Above button
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setSheetState(() => condition = 'above'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: condition == 'above'
                                    ? const Color(0xFF1A73E8)          // ← blue when selected
                                    : const Color(0xFF1A73E8).withOpacity(0.08),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFF1A73E8).withOpacity(0.6), // ← border
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.arrow_upward,
                                    color: condition == 'above'
                                        ? Colors.white                  // ← white when selected
                                        : const Color(0xFF1A73E8),      // ← blue when not
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Above',
                                    style: TextStyle(
                                      color: condition == 'above'
                                          ? Colors.white                 // ← white when selected
                                          : const Color(0xFF1A73E8),     // ← blue when not
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 10),

                        // Below button
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setSheetState(() => condition = 'below'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: condition == 'below'
                                    ? const Color(0xFF1A73E8)           // ← blue when selected
                                    : const Color(0xFF1A73E8).withOpacity(0.08),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFF1A73E8).withOpacity(0.6), // ← border
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.arrow_downward,
                                    color: condition == 'below'
                                        ? Colors.white                  // ← white when selected
                                        : const Color(0xFF1A73E8),      // ← blue when not
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Below',
                                    style: TextStyle(
                                      color: condition == 'below'
                                          ? Colors.white                 // ← white when selected
                                          : const Color(0xFF1A73E8),     // ← blue when not
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // ── Target rate input ──────────────────────
                    const Text(
                      'Target Rate:',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: rateController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        hintText: 'e.g. 280.00',
                        hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
                        prefixIcon: const Icon(
                          Icons.track_changes,
                          color: Color(0xFF1A73E8), // ← fixed blue
                          size: 20,
                        ),
                        filled: true,
                        fillColor: Theme.of(context).scaffoldBackgroundColor,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 13,
                          horizontal: 16,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: const Color(0xFF1A73E8).withOpacity(0.6),
                            width: 1,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: const Color(0xFF1A73E8).withOpacity(0.3), // ← blue border
                            width: 1,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF1A73E8), // ← full blue on focus
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // ── Save button ────────────────────────────
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1A73E8), // ← always blue
                          foregroundColor: Colors.white,             // ← always white text
                          elevation: 2,
                          shadowColor: const Color(0xFF1A73E8).withOpacity(0.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () async {
                          final rateText = rateController.text.trim();
                          if (rateText.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please enter a target rate'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }
                          final targetRate = double.tryParse(rateText);
                          if (targetRate == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please enter a valid rate'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }
                          await _alertService.saveAlert(
                            fromCode: fromCurrency!.code,
                            fromFlag: fromCurrency!.flag ?? '🌍',
                            toCode: toCurrency!.code,
                            toFlag: toCurrency!.flag ?? '🌍',
                            targetRate: targetRate,
                            condition: condition,
                          );
                          if (!context.mounted) return;
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Alert saved!'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        },
                        child: const Text(
                          'Save Alert',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white, // ← always white
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ── Alert card ────────────────────────────────────────
  Widget _buildAlertCard(BuildContext context, RateAlert alert) {
    final isTriggered = alert.isTriggered;
    final isAbove = alert.condition == 'above';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isTriggered
              ? Colors.green.withOpacity(0.3)
              : const Color(0xFF1A73E8).withOpacity(0.1),
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [

            // Status icon
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isTriggered
                    ? Colors.green.withOpacity(0.1)
                    : const Color(0xFF1A73E8).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isTriggered
                    ? Icons.check_circle_outline
                    : Icons.notifications_active_outlined,
                color: isTriggered ? Colors.green : const Color(0xFF1A73E8),
                size: 22,
              ),
            ),

            const SizedBox(width: 12),

            // Alert details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        alert.fromFlag,
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        alert.fromCode,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6),
                        child: Icon(
                          Icons.arrow_forward,
                          size: 14,
                          color: Color(0xFF1A73E8),
                        ),
                      ),
                      Text(
                        alert.toFlag,
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        alert.toCode,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  Row(
                    children: [
                      Icon(
                        isAbove ? Icons.arrow_upward : Icons.arrow_downward,
                        size: 12,
                        color: isAbove ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${isAbove ? 'Above' : 'Below'} ${alert.targetRate}',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Status badge + delete
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isTriggered
                        ? Colors.green.withOpacity(0.1)
                        : Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isTriggered ? '✅ Triggered' : '🟡 Watching',
                    style: TextStyle(
                      color: isTriggered ? Colors.green : Colors.orange,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                GestureDetector(
                  onTap: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        title: const Text('Delete Alert'),
                        content: const Text('Remove this rate alert?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true) {
                      await _alertService.deleteAlert(alert.id);
                    }
                  },
                  child: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                    size: 18,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A73E8), // ← always blue
        elevation: 0,
        title: const Text(
          'Rate Alerts',
          style: TextStyle(
            color: Colors.white, // ← always white on blue
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white), // ← always white
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white), // ← always white
            onPressed: () async {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Checking alerts...'),
                  duration: Duration(seconds: 1),
                ),
              );
              await _alertService.checkAlerts();
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Done checking alerts!'),
                  backgroundColor: Colors.green,
                  duration: Duration(seconds: 1),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: StreamBuilder<List<RateAlert>>(
              stream: _alertService.getUserAlerts(),
              builder: (context, snapshot) {

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF1A73E8),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.orange,
                          size: 48,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Index not created yet',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Check Logcat for a Firebase link\nand click it to create the index.',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                final alerts = snapshot.data ?? [];

                if (alerts.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [

                        // ── Icon circle ────────────────────────────────
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A73E8).withOpacity(0.1),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF1A73E8).withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: const Icon(
                            Icons.notifications_none,
                            size: 64,
                            color: Color(0xFF1A73E8),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // ── Title ──────────────────────────────────────
                        const Text(
                          'No Rate Alerts Yet',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        // ── Subtitle ───────────────────────────────────
                        const Text(
                          'Tap + to set your first alert',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),

                        const SizedBox(height: 32),

                        // ── Add Alert button ───────────────────────────
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1A73E8), // ← always blue
                            foregroundColor: Colors.white,            // ← always white text
                            padding: const EdgeInsets.symmetric(
                              horizontal: 28,
                              vertical: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                            shadowColor: const Color(0xFF1A73E8).withOpacity(0.4),
                          ),
                          onPressed: _showAddAlertSheet,
                          icon: const Icon(Icons.add, color: Colors.white),
                          label: const Text(
                            'Add Alert',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Colors.white, // ← always white regardless of theme
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A73E8).withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF1A73E8).withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: Color(0xFF1A73E8),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Alerts checked on app open. Tap 🔄 to check now.',
                              style: TextStyle(
                                color: const Color(0xFF1A73E8)
                                    .withOpacity(0.8),
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding:
                        const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: alerts.length,
                        itemBuilder: (context, index) {
                          return _buildAlertCard(context, alerts[index]);
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF1A73E8), // ← always blue
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(100),
          side: BorderSide(
            color: Colors.black.withOpacity(0.3), // ← dark border on blue
            width: 2,
          ),
        ),
        onPressed: _showAddAlertSheet,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
