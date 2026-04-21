import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/admin_service.dart';
import '../widgets/admin_drawer.dart';
import '../../../core/routes/app_routes.dart';

class AdminFeedbackScreen extends StatefulWidget {
  final bool embedded;
  const AdminFeedbackScreen({super.key, this.embedded = false});

  @override
  State<AdminFeedbackScreen> createState() =>
      _AdminFeedbackScreenState();
}

class _AdminFeedbackScreenState extends State<AdminFeedbackScreen> {
  final AdminService _adminService = AdminService();

  // ── Delete feedback confirmation ──────────────────────
  Future<void> _confirmDelete(String docId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'Delete Feedback',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Are you sure you want to delete this feedback?',
          style: TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel',
                style: TextStyle(color: Colors.grey)),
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
      await _adminService.deleteFeedback(docId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Feedback deleted successfully'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  // ── Star rating widget ────────────────────────────────
  Widget _buildStars(int rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < rating ? Icons.star_rounded : Icons.star_outline_rounded,
          color: const Color(0xFFFFB800),
          size: 16,
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // ── AppBar ────────────────────────────────────────
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A73E8),
        elevation: 0,
        title: const Text(
          'User Feedback',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      // ── Drawer ────────────────────────────────────────
      drawer: const AdminDrawer(
          currentRoute: AppRoutes.adminFeedback),

      body: StreamBuilder<QuerySnapshot>(
        stream: _adminService.getAllFeedback(),
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF1A73E8),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF9C27B0).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.rate_review_outlined,
                      size: 64,
                      color: Color(0xFF9C27B0),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No Feedback Yet',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Users have not submitted any feedback yet',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          final docs = snapshot.data!.docs;

          // ── Calculate average rating ───────────────
          double avgRating = 0;
          int ratedCount = 0;
          for (final doc in docs) {
            final data = doc.data() as Map<String, dynamic>;
            final rating = data['rating'];
            if (rating != null) {
              avgRating += (rating as num).toDouble();
              ratedCount++;
            }
          }
          if (ratedCount > 0) avgRating /= ratedCount;

          return Column(
            children: [

              // ── Summary banner ─────────────────────
              Container(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF9C27B0).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFF9C27B0).withOpacity(0.2),
                  ),
                ),
                child: Row(
                  children: [

                    // Total count
                    const Icon(
                      Icons.rate_review_outlined,
                      color: Color(0xFF9C27B0),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${docs.length} review${docs.length == 1 ? '' : 's'}',
                      style: const TextStyle(
                        color: Color(0xFF9C27B0),
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),

                    const Spacer(),

                    // Average rating
                    if (ratedCount > 0) ...[
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFFFB800),
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Avg: ${avgRating.toStringAsFixed(1)}',
                        style: const TextStyle(
                          color: Color(0xFFFFB800),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // ── Feedback list ──────────────────────
              Expanded(
                child: ListView.builder(
                  padding:
                  const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data =
                    docs[index].data() as Map<String, dynamic>;
                    final docId = docs[index].id;
                    return _buildFeedbackCard(
                        context, data, docId);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ── Feedback card ─────────────────────────────────────
  Widget _buildFeedbackCard(
      BuildContext context,
      Map<String, dynamic> data,
      String docId,
      ) {
    final name = data['fullName'] ?? data['name'] ?? 'Anonymous';
    final email = data['userEmail'] ?? data['email'] ?? '';
    final comment = data['comment'] ?? data['message'] ?? '';
    final rating = (data['rating'] as num?)?.toInt() ?? 0;
    final createdAt = data['createdAt']?.toDate();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF9C27B0).withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF9C27B0).withOpacity(0.05),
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

            // ── Top — name + date ──────────────────────
            Row(
              children: [

                // Avatar
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color:
                    const Color(0xFF9C27B0).withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF9C27B0)
                          .withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: const Icon(
                    Icons.person_outline,
                    color: Color(0xFF9C27B0),
                    size: 20,
                  ),
                ),

                const SizedBox(width: 12),

                // Name + email
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      if (email.isNotEmpty)
                        Text(
                          email,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 11,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),

                // Date
                if (createdAt != null)
                  Text(
                    '${createdAt.day}/${createdAt.month}/${createdAt.year}',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 10),

            // ── Star rating ────────────────────────────
            if (rating > 0) ...[
              _buildStars(rating),
              const SizedBox(height: 8),
            ],

            // ── Comment ────────────────────────────────
            if (comment.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF9C27B0).withOpacity(0.05),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: const Color(0xFF9C27B0).withOpacity(0.1),
                  ),
                ),
                child: Text(
                  comment,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ),

            const SizedBox(height: 10),

            // ── Delete button ──────────────────────────
            GestureDetector(
              onTap: () => _confirmDelete(docId),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.delete_outline,
                        color: Colors.red, size: 14),
                    SizedBox(width: 4),
                    Text(
                      'Delete Feedback',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}