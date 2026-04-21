import 'package:flutter/material.dart';
import 'package:currency_picker/currency_picker.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../home/services/chart_service.dart';

class ExchangeInfoScreen extends StatefulWidget {
  const ExchangeInfoScreen({super.key});

  @override
  State<ExchangeInfoScreen> createState() => _ExchangeInfoScreenState();
}

class _ExchangeInfoScreenState extends State<ExchangeInfoScreen> {

  final ChartService _chartService = ChartService();

  Currency? _fromCurrency;
  Currency? _toCurrency;

  List<ChartDataPoint> _chartData = [];
  bool _isLoading = false;
  String _selectedPeriod = '7 Days';
  final List<String> _periods = ['7 Days', '30 Days'];

  // Rate stats
  double _currentRate = 0;
  double _highRate = 0;
  double _lowRate = 0;
  double _avgRate = 0;
  double _changePercent = 0;

  @override
  void initState() {
    super.initState();
    final currencies = CurrencyService().getAll();
    _fromCurrency = currencies.firstWhere((c) => c.code == 'USD');
    _toCurrency = currencies.firstWhere((c) => c.code == 'PKR');
    _loadData();
  }

  // ── Load data ─────────────────────────────────────────
  Future<void> _loadData() async {
    if (_fromCurrency == null || _toCurrency == null) return;

    setState(() {
      _isLoading = true;
      _chartData = [];
    });

    final data = _selectedPeriod == '7 Days'
        ? await _chartService.getWeeklyRates(
      from: _fromCurrency!.code,
      to: _toCurrency!.code,
    )
        : await _chartService.getMonthlyRates(
      from: _fromCurrency!.code,
      to: _toCurrency!.code,
    );

    if (data.isNotEmpty) {
      final rates = data.map((d) => d.rate).toList();
      setState(() {
        _chartData = data;
        _currentRate = rates.last;
        _highRate = rates.reduce((a, b) => a > b ? a : b);
        _lowRate = rates.reduce((a, b) => a < b ? a : b);
        _avgRate = rates.reduce((a, b) => a + b) / rates.length;
        _changePercent = ((rates.last - rates.first) / rates.first) * 100;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  // ── Open currency picker ──────────────────────────────
  void _openPicker({required bool isFrom}) {
    showCurrencyPicker(
      context: context,
      showFlag: true,
      showCurrencyName: true,
      showCurrencyCode: true,
      onSelect: (Currency currency) {
        setState(() {
          if (isFrom) {
            _fromCurrency = currency;
          } else {
            _toCurrency = currency;
          }
        });
        _loadData();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPositive = _changePercent >= 0;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A73E8),
        elevation: 0,
        title: const Text(
          'Exchange Rate Info',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // ── Currency pair selector ─────────────
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A73E8),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1A73E8).withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [

                        Row(
                          children: [

                            // ── From selector ──────────────────────────
                            Expanded(
                              child: GestureDetector(
                                onTap: () => _openPicker(isFrom: true),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.3),
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [

                                      // ── Flag ──────────────────────────
                                      Text(
                                        _fromCurrency?.flag ?? '🌍',
                                        style: const TextStyle(fontSize: 22),
                                      ),
                                      const SizedBox(width: 8),

                                      // ── Name — ellipsis on overflow ───
                                      Expanded(
                                        child: Text(
                                          _fromCurrency?.name ?? 'US Dollar',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                          maxLines: 1,                      // ← fixed
                                          overflow: TextOverflow.ellipsis,  // ← fixed
                                        ),
                                      ),

                                      Icon(
                                        Icons.keyboard_arrow_down,
                                        color: Colors.white.withOpacity(0.8),
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            // ── Swap button ────────────────────────────
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  final temp = _fromCurrency;
                                  _fromCurrency = _toCurrency;
                                  _toCurrency = temp;
                                });
                                _loadData();
                              },
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 8),
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.3),
                                    width: 1,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.swap_horiz,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),

                            // ── To selector ────────────────────────────
                            Expanded(
                              child: GestureDetector(
                                onTap: () => _openPicker(isFrom: false),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.3),
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [

                                      // ── Flag ──────────────────────────
                                      Text(
                                        _toCurrency?.flag ?? '🌍',
                                        style: const TextStyle(fontSize: 22),
                                      ),
                                      const SizedBox(width: 8),

                                      // ── Name — ellipsis on overflow ───
                                      Expanded(
                                        child: Text(
                                          _toCurrency?.name ?? 'Pakistani Rupee',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                          maxLines: 1,                      // ← fixed
                                          overflow: TextOverflow.ellipsis,  // ← fixed
                                        ),
                                      ),

                                      Icon(
                                        Icons.keyboard_arrow_down,
                                        color: Colors.white.withOpacity(0.8),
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

                        // ── Current rate display ───────────────────────
                        if (_currentRate > 0) ...[
                          Text(
                            '1 ${_fromCurrency?.code} =',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                _currentRate.toStringAsFixed(4),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Text(
                                  _toCurrency?.code ?? '',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: isPositive
                                      ? Colors.green.withOpacity(0.3)
                                      : Colors.red.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      isPositive
                                          ? Icons.trending_up
                                          : Icons.trending_down,
                                      color: Colors.white,
                                      size: 14,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${isPositive ? '+' : ''}${_changePercent.toStringAsFixed(2)}%',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Stats cards ────────────────────────
                  if (_currentRate > 0)
                    Row(
                      children: [
                        _buildStatCard(
                          context,
                          'High',
                          _highRate.toStringAsFixed(2),
                          Icons.arrow_upward,
                          Colors.green,
                        ),
                        const SizedBox(width: 10),
                        _buildStatCard(
                          context,
                          'Low',
                          _lowRate.toStringAsFixed(2),
                          Icons.arrow_downward,
                          Colors.red,
                        ),
                        const SizedBox(width: 10),
                        _buildStatCard(
                          context,
                          'Average',
                          _avgRate.toStringAsFixed(2),
                          Icons.bar_chart,
                          const Color(0xFF1A73E8),
                        ),
                      ],
                    ),

                  const SizedBox(height: 16),

                  // ── Chart card ─────────────────────────
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF1A73E8).withOpacity(0.6), // ← blue border
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Theme.of(context).shadowColor.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        // Period tabs
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Historical Trend',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            Row(
                              children: _periods.map((period) {
                                final isSelected =
                                    _selectedPeriod == period;
                                return GestureDetector(
                                  onTap: () {
                                    setState(
                                          () => _selectedPeriod = period,
                                    );
                                    _loadData();
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.only(left: 6),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? const Color(0xFF1A73E8)
                                          : const Color(0xFF1A73E8)
                                          .withOpacity(0.08),
                                      borderRadius:
                                      BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      period,
                                      style: TextStyle(
                                        color: isSelected
                                            ? Colors.white
                                            : const Color(0xFF1A73E8),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Chart
                        if (_isLoading)
                          const SizedBox(
                            height: 200,
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFF1A73E8),
                              ),
                            ),
                          )
                        else if (_chartData.isEmpty)
                          const SizedBox(
                            height: 200,
                            child: Center(
                              child: Text(
                                'No data available',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ),
                          )
                        else
                          SizedBox(
                            height: 200,
                            child: LineChart(
                              LineChartData(
                                gridData: FlGridData(
                                  show: true,
                                  drawVerticalLine: false,
                                  getDrawingHorizontalLine: (value) =>
                                      FlLine(
                                        color: Theme.of(context).dividerColor,
                                        strokeWidth: 1,
                                      ),
                                ),
                                borderData: FlBorderData(show: false),
                                titlesData: FlTitlesData(
                                  leftTitles: const AxisTitles(
                                    sideTitles:
                                    SideTitles(showTitles: false),
                                  ),
                                  rightTitles: const AxisTitles(
                                    sideTitles:
                                    SideTitles(showTitles: false),
                                  ),
                                  topTitles: const AxisTitles(
                                    sideTitles:
                                    SideTitles(showTitles: false),
                                  ),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 22,
                                      interval: _selectedPeriod == '7 Days'
                                          ? 1
                                          : 5,
                                      getTitlesWidget: (value, meta) {
                                        final index = value.toInt();
                                        if (index < 0 ||
                                            index >=
                                                _chartData.length) {
                                          return const Text('');
                                        }
                                        return Text(
                                          _chartData[index].date,
                                          style: const TextStyle(
                                            fontSize: 9,
                                            color: Colors.grey,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                lineBarsData: [
                                  LineChartBarData(
                                    spots: _chartData
                                        .asMap()
                                        .entries
                                        .map((e) => FlSpot(
                                      e.key.toDouble(),
                                      e.value.rate,
                                    ))
                                        .toList(),
                                    isCurved: true,
                                    color: const Color(0xFF1A73E8),
                                    barWidth: 3,
                                    isStrokeCapRound: true,
                                    dotData: FlDotData(
                                      show:
                                      _selectedPeriod == '7 Days',
                                      getDotPainter: (spot, percent,
                                          bar, index) =>
                                          FlDotCirclePainter(
                                            radius: 4,
                                            color: Colors.white,
                                            strokeWidth: 2,
                                            strokeColor:
                                            const Color(0xFF1A73E8),
                                          ),
                                    ),
                                    belowBarData: BarAreaData(
                                      show: true,
                                      gradient: LinearGradient(
                                        colors: [
                                          const Color(0xFF1A73E8)
                                              .withOpacity(0.3),
                                          const Color(0xFF1A73E8)
                                              .withOpacity(0.0),
                                        ],
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                        const SizedBox(height: 8),

                        Center(
                          child: Text(
                            _selectedPeriod == '7 Days'
                                ? 'Last 7 days trend'
                                : 'Last 30 days trend',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Rate details car

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF1A73E8).withOpacity(0.7),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Theme.of(context).shadowColor.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Rate Details',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _buildDetailRow(
                          context,
                          'Current Rate',
                          '${_currentRate.toStringAsFixed(4)} ${_toCurrency?.code}',
                          Icons.currency_exchange,
                        ),
                        _buildDetailRow(
                          context,
                          'Period High',
                          '${_highRate.toStringAsFixed(4)} ${_toCurrency?.code}',
                          Icons.arrow_upward,
                          color: Colors.green,
                        ),
                        _buildDetailRow(
                          context,
                          'Period Low',
                          '${_lowRate.toStringAsFixed(4)} ${_toCurrency?.code}',
                          Icons.arrow_downward,
                          color: Colors.red,
                        ),
                        _buildDetailRow(
                          context,
                          'Average Rate',
                          '${_avgRate.toStringAsFixed(4)} ${_toCurrency?.code}',
                          Icons.bar_chart,
                        ),
                        _buildDetailRow(
                          context,
                          'Change',
                          '${_changePercent >= 0 ? '+' : ''}${_changePercent.toStringAsFixed(2)}%',
                          _changePercent >= 0
                              ? Icons.trending_up
                              : Icons.trending_down,
                          color: _changePercent >= 0 ? Colors.green : Colors.red,
                          isLast: true,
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

  // ── Stat card ─────────────────────────────────────────
  Widget _buildStatCard(
      BuildContext context,
      String label,
      String value,
      IconData icon,
      Color color,
      ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.6), // ← colored border matching card
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3), // ← colored shadow matching card
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 16),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
  // ── Detail row ────────────────────────────────────────
  Widget _buildDetailRow(
      BuildContext context,
      String label,
      String value,
      IconData icon, {
        Color color = const Color(0xFF1A73E8),
        bool isLast = false,
      }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                ),
              ),
              const Spacer(),
              Text(
                value,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: color,
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(
            height: 1,
            color: Theme.of(context).dividerColor,
          ),
      ],
    );
  }
}
