import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  Future<void> _handleAccept(
    BuildContext context,
    Map<String, dynamic> data,
  ) async {
    final currentEmail = FirebaseAuth.instance.currentUser?.email?.trim();
    if (currentEmail == null || currentEmail.isEmpty) return;

    final invitationId = data['id'] as String?;
    final projectId = data['projectId'] as String?;

    if (invitationId == null || projectId == null || projectId.isEmpty) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(color: Color(0xFF4F46E5)),
      ),
    );

    try {
      final projectRef =
          FirebaseFirestore.instance.collection('projects').doc(projectId);
      final inviteRef = FirebaseFirestore.instance
          .collection('invitations')
          .doc(invitationId);

      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final projectSnapshot = await transaction.get(projectRef);

        if (projectSnapshot.exists) {
          final currentMembers =
              List<dynamic>.from(projectSnapshot.data()?['members'] ?? []);
          if (!currentMembers.contains(currentEmail)) {
            currentMembers.add(currentEmail);
            transaction.update(projectRef, {'members': currentMembers});
          }
        }

        transaction.update(inviteRef, {'status': 'accepted'});
      });

      if (!context.mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Berhasil bergabung ke dalam project!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menerima undangan: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _handleReject(
    BuildContext context,
    Map<String, dynamic> data,
  ) async {
    final invitationId = data['id'] as String?;
    if (invitationId == null || invitationId.isEmpty) return;

    try {
      await FirebaseFirestore.instance
          .collection('invitations')
          .doc(invitationId)
          .update({'status': 'rejected'});

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Undangan ditolak'),
          backgroundColor: Colors.orange,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menolak undangan: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentEmail = FirebaseAuth.instance.currentUser?.email?.trim() ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFF0B1220),
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white70),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: const Color(0xFF0B1220),
        elevation: 0,
      ),
      body: currentEmail.isEmpty
          ? const Center(
              child: Text(
                'Silakan login untuk melihat notifikasi undangan.',
                style: TextStyle(color: Color(0xFF94A3B8)),
              ),
            )
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('invitations')
                  .where('invitedEmail', isEqualTo: currentEmail)
                  .where('status', isEqualTo: 'pending')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF4F46E5)),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        'Gagal memuat undangan.\n\nEror: ${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  );
                }

                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.notifications_off_outlined,
                            size: 64, color: Color(0xFF94A3B8)),
                        SizedBox(height: 16),
                        Text(
                          'Tidak ada undangan pending.',
                          style: TextStyle(
                            color: Color(0xFF94A3B8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(24),
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    data['id'] = doc.id;

                    final projectName =
                        (data['projectName'] as String?) ?? 'Project';
                    final senderEmail =
                        (data['senderEmail'] as String?) ?? 'Unknown';
                    final invitedEmail =
                        (data['invitedEmail'] as String?) ?? '';

                    return _buildInvitationItem(
                      context,
                      projectName: projectName,
                      senderEmail: senderEmail,
                      invitedEmail: invitedEmail,
                      data: data,
                    );
                  },
                );
              },
            ),
    );
  }

  Widget _buildInvitationItem(
    BuildContext context, {
    required String projectName,
    required String senderEmail,
    required String invitedEmail,
    required Map<String, dynamic> data,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1A2B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF263244)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFF4F46E5).withOpacity(0.12),
                child: const Icon(Icons.group_add_outlined,
                    color: Color(0xFF8B5CF6)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                          height: 1.3,
                        ),
                        children: [
                          TextSpan(
                            text: senderEmail,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const TextSpan(
                              text:
                                  ' mengundang Anda untuk bergabung ke proyek '),
                          TextSpan(
                            text: projectName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF8B5CF6),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tujuan: $invitedEmail',
                      style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _handleAccept(context, data),
                  icon: const Icon(Icons.check, size: 16),
                  label: const Text('Terima'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4F46E5),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _handleReject(context, data),
                  icon: const Icon(Icons.close, size: 16),
                  label: const Text('Tolak'),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    foregroundColor: Colors.redAccent,
                    side: BorderSide(color: Colors.red.shade200),
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}
