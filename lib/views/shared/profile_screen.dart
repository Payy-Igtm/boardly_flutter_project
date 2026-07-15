import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _auth = FirebaseAuth.instance;

  void _showAccountSettings(User user) {
    final nameController = TextEditingController(text: user.displayName ?? '');
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            top: 20,
            left: 24,
            right: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Pengaturan Akun',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Nama Lengkap',
                    hintText: 'Masukkan nama baru Anda',
                    prefixIcon: const Icon(Icons.person_outline, size: 20),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF263244)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF263244)),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide(
                        color: Color(0xFF4F46E5),
                        width: 1.5,
                      ),
                    ),
                    filled: true,
                    fillColor: const Color(0xFF0F1A2B),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama tidak boleh kosong';
                    }
                    return null;
                  },
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      try {
                        await user
                            .updateDisplayName(nameController.text.trim());
                        if (context.mounted) {
                          setState(() {});
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Nama akun berhasil diperbarui'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Gagal memperbarui profil'),
                              backgroundColor: Colors.redAccent,
                            ),
                          );
                        }
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4F46E5),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Simpan Perubahan',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showChangePhotoDialog() async {
    if (!mounted) return;

    const avatars = [
      _AiAvatarType.spark,
      _AiAvatarType.ring,
      _AiAvatarType.gradient,
      _AiAvatarType.blob
    ];

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Pilih Avatar AI',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              const SizedBox(height: 8),
              const Text(
                'Avatar AI ini hanya menggunakan tampilan lokal (tanpa upload foto).',
                style: TextStyle(color: Color(0xFF94A3B8)),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: avatars
                    .map(
                      (type) => InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: () {
                          setState(() {
                            _selectedAvatarType = type;
                          });
                          if (context.mounted) Navigator.pop(context);
                        },
                        child: _AiAvatarPreview(
                            type: type,
                            seed: _auth.currentUser?.email ??
                                _auth.currentUser?.uid ??
                                'seed'),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4F46E5),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text('Selesai',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _launchHelpEmail(User user) async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'support@boardly.app',
      queryParameters: {
        'subject':
            '[Boardly Support] Kendala Aplikasi - ${user.displayName ?? "User"}',
        'body':
            'Halo Tim Support Boardly,\n\nSaya mengalami kendala berikut:\n[Tuliskan kendala Anda di sini]\n\nDetail Akun:\nEmail: ${user.email}',
      },
    );

    if (await canLaunchUrl(emailLaunchUri)) {
      await launchUrl(emailLaunchUri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat membuka aplikasi email bawaan sistem'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  Future<void> _handleLogout() async {
    await _auth.signOut();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = _auth.currentUser;
    final String userDisplayName = currentUser?.displayName ?? 'User Boardly';
    final String userEmail = currentUser?.email ?? 'email@domain.com';
    final String userInitials = userDisplayName.isNotEmpty
        ? userDisplayName.substring(0, 1).toUpperCase()
        : 'B';

    return Scaffold(
      backgroundColor: const Color(0xFF0B1220),
      appBar: AppBar(
        title: const Text('Profile',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF0B1220),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Color(0xFF8B5CF6)),
            onPressed: currentUser != null
                ? () => _showAccountSettings(currentUser)
                : null,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _ProfileAvatar(userInitials: userInitials),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _showChangePhotoDialog,
                icon: const Icon(Icons.camera_alt_outlined,
                    size: 18, color: Color(0xFF8B5CF6)),
                label: const Text(
                  'Ganti Foto',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Color(0xFF8B5CF6)),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              userDisplayName,
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFEDE9FE).withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF263244)),
              ),
              child: Text(
                userEmail,
                style: const TextStyle(
                    color: Color(0xFF8B5CF6), fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 32),
            _buildListItem(Icons.lock_outline, 'Pengaturan Akun',
                onTap: currentUser != null
                    ? () => _showAccountSettings(currentUser)
                    : () {}),
            _buildListItem(Icons.help_outline, 'Help & Support',
                onTap: currentUser != null
                    ? () => _launchHelpEmail(currentUser)
                    : () {}),
            const Divider(height: 40, color: Color(0xFF263244)),
            _buildListItem(
              Icons.logout,
              'Logout',
              isDestructive: true,
              onTap: _handleLogout,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListItem(IconData icon, String title,
      {required VoidCallback onTap, bool isDestructive = false}) {
    final Color leadingColor = isDestructive ? Colors.red : _hashColor(title);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 0),
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: leadingColor.withOpacity(0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: leadingColor),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDestructive ? Colors.red : Colors.white70,
          fontWeight: FontWeight.bold,
        ),
      ),
      trailing: const Icon(Icons.arrow_forward_ios,
          size: 14, color: Color(0xFF94A3B8)),
      onTap: onTap,
    );
  }

  Color _hashColor(String input) {
    final hash = input.codeUnits.fold<int>(0, (p, e) => p + e);
    final palette = [
      const Color(0xFF4F46E5),
      const Color(0xFF06B6D4),
      const Color(0xFF10B981),
      const Color(0xFFF59E0B),
      const Color(0xFFEC4899),
      const Color(0xFF8B5CF6),
    ];
    return palette[hash % palette.length];
  }
}

enum _AiAvatarType { spark, ring, gradient, blob }

_AiAvatarType _selectedAvatarType = _AiAvatarType.spark;

class _AiAvatarPreview extends StatelessWidget {
  final _AiAvatarType type;
  final String seed;

  const _AiAvatarPreview({required this.type, required this.seed});

  @override
  Widget build(BuildContext context) {
    final hash = seed.codeUnits.fold<int>(0, (p, e) => p + e);
    final hue = (hash % 360).toDouble();

    Widget inner;
    switch (type) {
      case _AiAvatarType.spark:
        inner = const Icon(Icons.auto_awesome, color: Colors.white, size: 20);
        break;
      case _AiAvatarType.ring:
        inner = const Icon(Icons.circle, color: Colors.white, size: 20);
        break;
      case _AiAvatarType.gradient:
        inner = const Icon(Icons.gradient, color: Colors.white, size: 20);
        break;
      case _AiAvatarType.blob:
        inner = const Icon(Icons.blur_on, color: Colors.white, size: 20);
        break;
    }

    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: _aiBgColor(type, hue),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: _aiBgColor(type, hue).withOpacity(0.25),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(child: inner),
    );
  }

  Color _aiBgColor(_AiAvatarType type, double hue) {
    switch (type) {
      case _AiAvatarType.spark:
        return HSVColor.fromAHSV(1, hue, 0.75, 0.9).toColor();
      case _AiAvatarType.ring:
        return HSVColor.fromAHSV(1, (hue + 40) % 360, 0.7, 0.9).toColor();
      case _AiAvatarType.gradient:
        return HSVColor.fromAHSV(1, (hue + 80) % 360, 0.7, 0.9).toColor();
      case _AiAvatarType.blob:
        return HSVColor.fromAHSV(1, (hue + 160) % 360, 0.7, 0.9).toColor();
    }
  }
}

class _ProfileAvatar extends StatelessWidget {
  final String userInitials;

  const _ProfileAvatar({required this.userInitials});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 54,
      backgroundColor: Colors.transparent,
      child: Container(
        width: 108,
        height: 108,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFF263244)),
        ),
        child: Center(
          child:
              _AiAvatarPreview(type: _selectedAvatarType, seed: userInitials),
        ),
      ),
    );
  }
}
