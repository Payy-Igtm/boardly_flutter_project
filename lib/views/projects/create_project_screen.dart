import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class CreateProjectScreen extends StatefulWidget {
  const CreateProjectScreen({super.key});

  @override
  State<CreateProjectScreen> createState() => _CreateProjectScreenState();
}

class _CreateProjectScreenState extends State<CreateProjectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();

  DateTime? _selectedDeadline;
  bool _isSubmitting = false;

  // UI: anggota tim dihapus (sesuai komentar di repo)
  late List<String> _members;

  @override
  void initState() {
    super.initState();
    _members = <String>[];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  String _formatDeadline(DateTime d) {
    return DateFormat('d MMMM yyyy').format(d);
  }

  Future<void> _pickDeadline() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked == null) return;
    setState(() => _selectedDeadline = picked);
  }

  Future<void> _submit() async {
    final formOk = _formKey.currentState?.validate() ?? false;
    if (!formOk) return;

    if (_selectedDeadline == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Deadline wajib diisi'),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final name = _nameController.text.trim();
      final desc = _descController.text.trim();
      final deadline = _formatDeadline(_selectedDeadline!);

      final email = FirebaseAuth.instance.currentUser?.email;
      if (email == null || email.trim().isEmpty) {
        throw Exception(
            'Email user tidak ditemukan. Pastikan user sudah login.');
      }

      final members = <String>{email.trim()};
      for (var m in _members) {
        if (m.trim().isNotEmpty) {
          members.add(m.trim());
        }
      }

      final projectRef =
          await FirebaseFirestore.instance.collection('projects').add({
        'name': name,
        'desc': desc,
        'deadline': deadline,
        'progress': 0.0,
        'members': members.toList(),
        'userEmail': email.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      for (final m in _members) {
        final invitedEmail = m.trim();
        if (invitedEmail.isEmpty) continue;

        await FirebaseFirestore.instance.collection('invitations').add({
          'projectId': projectRef.id,
          'projectName': name,
          'invitedEmail': invitedEmail,
          'senderEmail': email.trim(),
          'status': 'pending',
          'timestamp': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan project: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1220),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B1220),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white70),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Buat Project Baru',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              onPressed: _isSubmitting ? null : _submit,
              child: Text(
                _isSubmitting ? 'Menyimpan...' : 'Simpan',
                style: TextStyle(
                  color: _isSubmitting ? Colors.grey : const Color(0xFF4F46E5),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Nama Project',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFE5E7EB),
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFF0F1A2B),
                    hintText: 'Masukkan nama project',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFF263244)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: const BorderRadius.all(Radius.circular(14)),
                      borderSide: const BorderSide(
                        color: Color(0xFF4F46E5),
                      ),
                    ),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Nama project wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                const Text(
                  'Deskripsi',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFE5E7EB),
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descController,
                  style: const TextStyle(color: Colors.white),
                  maxLines: 4,
                  minLines: 3,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFF0F1A2B),
                    hintText: 'Masukkan deskripsi project',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFF263244)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: const BorderRadius.all(Radius.circular(14)),
                      borderSide: const BorderSide(
                        color: Color(0xFF4F46E5),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Deadline',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFE5E7EB),
                  ),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: _pickDeadline,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F1A2B),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF263244)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _selectedDeadline == null
                              ? 'Pilih tanggal deadline'
                              : _formatDeadline(_selectedDeadline!),
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: _selectedDeadline == null
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFFE5E7EB),
                          ),
                        ),
                        const Icon(
                          Icons.calendar_today,
                          color: Color(0xFF8B5CF6),
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
