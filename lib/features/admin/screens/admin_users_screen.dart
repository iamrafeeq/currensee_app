import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/admin_service.dart';

class AdminUsersScreen extends StatefulWidget {
  final bool embedded;
  const AdminUsersScreen({super.key, this.embedded = false});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final AdminService _adminService = AdminService();
  final TextEditingController _searchController =
  TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ── Delete user confirmation ──────────────────────────
  Future<void> _confirmDelete(String uid, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'Delete User',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Are you sure you want to delete "$name"? This cannot be undone.',
          style: const TextStyle(color: Colors.grey),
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
      await _adminService.deleteUser(uid);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User deleted successfully'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  // ── Toggle admin role ─────────────────────────────────
  Future<void> _toggleAdminRole(
      String uid,
      String name,
      bool isCurrentlyAdmin,
      ) async {
    final action = isCurrentlyAdmin ? 'Remove Admin' : 'Make Admin';
    final actionColor =
    isCurrentlyAdmin ? Colors.orange : const Color(0xFF1A73E8);

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          action,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          isCurrentlyAdmin
              ? 'Remove admin privileges from "$name"?'
              : 'Give admin privileges to "$name"? They will have full access to the admin panel.',
          style: const TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel',
                style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: actionColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .update({
        'role': isCurrentlyAdmin ? 'user' : 'admin',
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isCurrentlyAdmin
                ? '$name is no longer an admin'
                : '$name is now an admin!',
          ),
          backgroundColor:
          isCurrentlyAdmin ? Colors.orange : Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    // ── Body content ──────────────────────────────────
    final body = Column(
      children: [

        // ── Search bar ──────────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          color: const Color(0xFF1A73E8),
          child: TextField(
            controller: _searchController,
            style: const TextStyle(color: Colors.white),
            onChanged: (value) =>
                setState(() => _searchQuery = value.toLowerCase()),
            decoration: InputDecoration(
              hintText: 'Search by name or email...',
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
                icon: const Icon(Icons.clear,
                    color: Colors.white70),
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

        // ── Users list ────────────────────────────────
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _adminService.getAllUsers(),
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
                    'No users found',
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }

              // ── Filter by search ─────────────────
              final docs = snapshot.data!.docs.where((doc) {
                final data =
                doc.data() as Map<String, dynamic>;
                final name = (data['fullName'] ?? '')
                    .toString()
                    .toLowerCase();
                final email = (data['email'] ?? '')
                    .toString()
                    .toLowerCase();
                return _searchQuery.isEmpty ||
                    name.contains(_searchQuery) ||
                    email.contains(_searchQuery);
              }).toList();

              return Column(
                children: [

                  // ── Count banner ─────────────────
                  Container(
                    margin: const EdgeInsets.fromLTRB(
                        16, 16, 16, 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A73E8)
                          .withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFF1A73E8)
                            .withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.people_outline,
                          color: Color(0xFF1A73E8),
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${docs.length} user${docs.length == 1 ? '' : 's'} found',
                          style: const TextStyle(
                            color: Color(0xFF1A73E8),
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── List ─────────────────────────
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(
                          16, 4, 16, 16),
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final data = docs[index].data()
                        as Map<String, dynamic>;
                        final uid = docs[index].id;
                        return _buildUserCard(
                            context, data, uid);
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
          'Manage Users',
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

  // ── User card ─────────────────────────────────────────
  Widget _buildUserCard(
      BuildContext context,
      Map<String, dynamic> data,
      String uid,
      ) {
    final name = data['fullName'] ?? 'Unknown';
    final email = data['email'] ?? '';
    final country = data['country'] ?? 'N/A';
    final phone = data['phone'] ?? 'N/A';
    final role = data['role'] ?? 'user';
    final createdAt = data['createdAt']?.toDate();
    final isAdmin = role == 'admin';

    // ── Prevent modifying your own account ────────────
    final currentUid =
        FirebaseAuth.instance.currentUser?.uid ?? '';
    final isCurrentUser = uid == currentUid;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF1A73E8).withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A73E8).withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Avatar ────────────────────────────────
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isAdmin
                    ? const Color(0xFF1A73E8).withOpacity(0.1)
                    : const Color(0xFF34A853).withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isAdmin
                      ? const Color(0xFF1A73E8).withOpacity(0.3)
                      : const Color(0xFF34A853).withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Icon(
                isAdmin
                    ? Icons.admin_panel_settings
                    : Icons.person_outline,
                color: isAdmin
                    ? const Color(0xFF1A73E8)
                    : const Color(0xFF34A853),
                size: 24,
              ),
            ),

            const SizedBox(width: 14),

            // ── User info ─────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // ── Name + role badge ──────────────
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isAdmin
                              ? const Color(0xFF1A73E8)
                              .withOpacity(0.1)
                              : const Color(0xFF34A853)
                              .withOpacity(0.1),
                          borderRadius:
                          BorderRadius.circular(20),
                          border: Border.all(
                            color: isAdmin
                                ? const Color(0xFF1A73E8)
                                .withOpacity(0.3)
                                : const Color(0xFF34A853)
                                .withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          isCurrentUser
                              ? 'YOU'
                              : role.toUpperCase(),
                          style: TextStyle(
                            color: isCurrentUser
                                ? Colors.orange
                                : isAdmin
                                ? const Color(0xFF1A73E8)
                                : const Color(0xFF34A853),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  // ── Email ──────────────────────────
                  Row(
                    children: [
                      const Icon(Icons.email_outlined,
                          size: 13, color: Colors.grey),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          email,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  // ── Phone + Country ────────────────
                  Row(
                    children: [
                      const Icon(Icons.phone_outlined,
                          size: 13, color: Colors.grey),
                      const SizedBox(width: 5),
                      Text(
                        phone,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(Icons.flag_outlined,
                          size: 13, color: Colors.grey),
                      const SizedBox(width: 5),
                      Text(
                        country,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  // ── Joined date ────────────────────
                  if (createdAt != null)
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 13,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Joined ${createdAt.day}/${createdAt.month}/${createdAt.year}',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),

                  // ── Action buttons — hide for self ─
                  if (!isCurrentUser) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [

                        // ── Make/Remove Admin button ──
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _toggleAdminRole(
                              uid,
                              name,
                              isAdmin,
                            ),
                            child: Container(
                              padding:
                              const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: isAdmin
                                    ? Colors.orange
                                    .withOpacity(0.08)
                                    : const Color(0xFF1A73E8)
                                    .withOpacity(0.08),
                                borderRadius:
                                BorderRadius.circular(8),
                                border: Border.all(
                                  color: isAdmin
                                      ? Colors.orange
                                      .withOpacity(0.3)
                                      : const Color(0xFF1A73E8)
                                      .withOpacity(0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    isAdmin
                                        ? Icons
                                        .remove_moderator_outlined
                                        : Icons
                                        .admin_panel_settings_outlined,
                                    color: isAdmin
                                        ? Colors.orange
                                        : const Color(
                                        0xFF1A73E8),
                                    size: 14,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isAdmin
                                        ? 'Remove Admin'
                                        : 'Make Admin',
                                    style: TextStyle(
                                      color: isAdmin
                                          ? Colors.orange
                                          : const Color(
                                          0xFF1A73E8),
                                      fontSize: 12,
                                      fontWeight:
                                      FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 8),

                        // ── Delete button ──────────────
                        GestureDetector(
                          onTap: () =>
                              _confirmDelete(uid, name),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color:
                              Colors.red.withOpacity(0.08),
                              borderRadius:
                              BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.red
                                    .withOpacity(0.3),
                              ),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.delete_outline,
                                    color: Colors.red,
                                    size: 14),
                                SizedBox(width: 4),
                                Text(
                                  'Delete',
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
                  ],

                  // ── You label for current user ─────
                  if (isCurrentUser) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.orange.withOpacity(0.3),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Colors.orange,
                            size: 13,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'This is your account',
                            style: TextStyle(
                              color: Colors.orange,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}