import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/admin_service.dart';

class AdminConversionsScreen extends StatefulWidget {
  final bool embedded;
  const AdminConversionsScreen({super.key, this.embedded = false});

  @override
  State<AdminConversionsScreen> createState() =>
      _AdminConversionsScreenState();
}

class _AdminConversionsScreenState
    extends State<AdminConversionsScreen> {
  final AdminService _adminService = AdminService();
  final TextEditingController _searchController =
  TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ── Delete conversion confirmation ────────────────────
  Future<void> _confirmDelete(String docId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'Delete Conversion',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Are you sure you want to delete this conversion record?',
          style: TextStyle(color: Colors.grey),
        ),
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
      await _adminService.deleteConversion(docId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Conversion deleted successfully'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  // ── Show conversion details popup ─────────────────────
  void _showConversionDetails(
      BuildContext context, {
        required String from,
        required String to,
        required double amount,
        required double result,
        required double rate,
        required DateTime? date,
        required String userEmail,
        required String userName,
        required String docId,
      }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          border: Border.all(
            color: const Color(0xFF1A73E8).withOpacity(0.3),
            width: 1,
          ),
        ),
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
              'Conversion Details',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            // ── Currency pair banner ───────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1A73E8),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1A73E8).withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    from,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Icon(
                      Icons.arrow_forward,
                      color: Colors.white70,
                      size: 24,
                    ),
                  ),
                  Text(
                    to,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ── Detail rows ────────────────────────────
            _buildDetailRow(
              icon: Icons.attach_money,
              color: const Color(0xFF34A853),
              label: 'Amount',
              value: '${amount.toStringAsFixed(2)} $from',
            ),
            _buildDetailRow(
              icon: Icons.check_circle_outline,
              color: const Color(0xFF1A73E8),
              label: 'Result',
              value: '${result.toStringAsFixed(2)} $to',
            ),
            _buildDetailRow(
              icon: Icons.trending_up,
              color: const Color(0xFFFF6D00),
              label: 'Exchange Rate',
              value: '1 $from = $rate $to',
            ),
            _buildDetailRow(
              icon: Icons.calendar_today_outlined,
              color: const Color(0xFF9C27B0),
              label: 'Date',
              value: date != null
                  ? '${date.day}/${date.month}/${date.year}'
                  : 'N/A',
            ),
            _buildDetailRow(
              icon: Icons.access_time,
              color: const Color(0xFFFBBC04),
              label: 'Time',
              value: date != null
                  ? '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}:${date.second.toString().padLeft(2, '0')}'
                  : 'N/A',
            ),
            _buildDetailRow(
              icon: Icons.person_outline,
              color: const Color(0xFF1A73E8),
              label: 'User',
              value: userName,
            ),
            _buildDetailRow(
              icon: Icons.email_outlined,
              color: Colors.grey,
              label: 'Email',
              value: userEmail,
            ),

            const SizedBox(height: 20),

            // ── Delete button ──────────────────────────
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text(
                  'Delete This Record',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                onPressed: () async {
                  Navigator.pop(context);
                  await _confirmDelete(docId);
                },
              ),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  // ── Detail row ────────────────────────────────────────
  Widget _buildDetailRow({
    required IconData icon,
    required Color color,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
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
          Flexible(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    // ── Body content ──────────────────────────────────
    final body = Column(
      children: [

        // ── Search bar ────────────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          color: const Color(0xFF1A73E8),
          child: TextField(
            controller: _searchController,
            style: const TextStyle(color: Colors.white),
            onChanged: (value) =>
                setState(() => _searchQuery = value.toLowerCase()),
            decoration: InputDecoration(
              hintText: 'Search by currency pair...',
              hintStyle: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 14,
              ),
              prefixIcon: Icon(
                Icons.search,
                color: Colors.white.withOpacity(0.8),
              ),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                icon: const Icon(
                  Icons.clear,
                  color: Colors.white70,
                ),
                onPressed: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
              )
                  : null,
              filled: true,
              fillColor: Colors.white.withOpacity(0.15),
              contentPadding: const EdgeInsets.symmetric(
                vertical: 10,
                horizontal: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Colors.white,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),

        // ── Conversions list ──────────────────────────
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _adminService.getAllConversions(),
            builder: (context, snapshot) {

              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF1A73E8),
                  ),
                );
              }

              if (!snapshot.hasData ||
                  snapshot.data!.docs.isEmpty) {
                return const Center(
                  child: Text(
                    'No conversions found',
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }

              // ── Filter by search ───────────────────
              final docs = snapshot.data!.docs.where((doc) {
                final data =
                doc.data() as Map<String, dynamic>;
                final from = (data['from'] ?? '')
                    .toString()
                    .toLowerCase();
                final to = (data['to'] ?? '')
                    .toString()
                    .toLowerCase();
                return _searchQuery.isEmpty ||
                    from.contains(_searchQuery) ||
                    to.contains(_searchQuery);
              }).toList();

              return Column(
                children: [

                  // ── Count banner ───────────────────
                  Container(
                    margin: const EdgeInsets.fromLTRB(
                        16, 16, 16, 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF34A853)
                          .withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFF34A853)
                            .withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.currency_exchange,
                          color: Color(0xFF34A853),
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${docs.length} conversion${docs.length == 1 ? '' : 's'} found',
                          style: const TextStyle(
                            color: Color(0xFF34A853),
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── List ──────────────────────────
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(
                          16, 4, 16, 16),
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final data = docs[index].data()
                        as Map<String, dynamic>;
                        final docId = docs[index].id;
                        return _buildConversionCard(
                            context, data, docId);
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );

    // ── Embedded — return body only ───────────────────
    if (widget.embedded) return body;

    // ── Standalone — wrap with Scaffold ───────────────
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A73E8),
        elevation: 0,
        title: const Text(
          'Conversions Log',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: body,
    );
  }

  // ── Conversion card ───────────────────────────────────
  Widget _buildConversionCard(
      BuildContext context,
      Map<String, dynamic> data,
      String docId,
      ) {
    final from = data['from'] ?? '';
    final to = data['to'] ?? '';
    final amount = (data['amount'] as num?)?.toDouble() ?? 0;
    final result = (data['result'] as num?)?.toDouble() ?? 0;
    final rate = (data['rate'] as num?)?.toDouble() ?? 0;
    final date = data['date']?.toDate();
    final uid = data['uid'] ?? '';

    // ── Fetch user email from Firestore ────────────────
    return FutureBuilder<DocumentSnapshot?>(
      future: uid.isNotEmpty
          ? FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get()
          : Future.value(null),
      builder: (context, userSnap) {
        final userData =
        userSnap.data?.data() as Map<String, dynamic>?;
        final userEmail = userData?['email'] ?? 'Unknown';
        final userName = userData?['fullName'] ?? 'Unknown';

        return GestureDetector(
          onTap: () => _showConversionDetails(
            context,
            from: from,
            to: to,
            amount: amount,
            result: result,
            rate: rate,
            date: date,
            userEmail: userEmail,
            userName: userName,
            docId: docId,
          ),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFF34A853).withOpacity(0.3),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF34A853).withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // ── Top row — pair + date ──────────
                  Row(
                    children: [

                      // Icon
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF34A853)
                              .withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.currency_exchange,
                          color: Color(0xFF34A853),
                          size: 18,
                        ),
                      ),

                      const SizedBox(width: 12),

                      // From → To
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  from,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 8),
                                  child: Icon(
                                    Icons.arrow_forward,
                                    size: 14,
                                    color: Color(0xFF34A853),
                                  ),
                                ),
                                Text(
                                  to,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              '1 $from = $rate $to',
                              style: const TextStyle(
                                color: Color(0xFF34A853),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Date
                      Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.end,
                        children: [
                          Text(
                            date != null
                                ? '${date.day}/${date.month}/${date.year}'
                                : '',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            date != null
                                ? '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}'
                                : '',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  Divider(
                    height: 20,
                    color: Theme.of(context).dividerColor,
                  ),

                  // ── Bottom row — amount + user + hint
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${amount.toStringAsFixed(2)} $from = ${result.toStringAsFixed(2)} $to',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 2),
                            // ── Show email ────────────
                            Text(
                              userEmail,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 11,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),

                      // ── Details hint button ────────
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A73E8)
                              .withOpacity(0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: Color(0xFF1A73E8),
                              size: 14,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Details',
                              style: TextStyle(
                                color: Color(0xFF1A73E8),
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
              ),
            ),
          ),
        );
      },
    );
  }
}