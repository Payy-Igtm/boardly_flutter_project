import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AddTaskScreen extends StatefulWidget {
  // ✨ Menggunakan String ID agar fleksibel dan tidak bentrok dengan class Model manapun
  final String projectId;

  const AddTaskScreen({super.key, required this.projectId});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  DateTime? _selectedDeadline;
  bool _isLoading = false;

  // Label (untuk ditampilkan di card)
  final TextEditingController _labelController = TextEditingController();

  // Tempat menampung email rekan tim yang dipilih (Multi-selection)
  final List<String> _selectedAssignees = [];

  // Status task (default To Do)
  // Disesuaikan dengan kolom status yang dipakai di ProjectBoardScreen
  String _selectedStatus = 'todo';

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _labelController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    return DateFormat('d MMMM yyyy').format(date);
  }

  Future<void> _pickDeadline() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedDeadline = picked;
      });
    }
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDeadline == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih deadline terlebih dahulu')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Simpan langsung ke sub-collection 'tasks' milik project terkait menggunakan ID
      await FirebaseFirestore.instance
          .collection('projects')
          .doc(widget.projectId)
          .collection('tasks')
          .add({
        'title': _titleController.text.trim(),
        'desc': _descController.text.trim(),
        'deadline': _formatDate(_selectedDeadline!),
        'status': _selectedStatus,
        'assignees': _selectedAssignees, // Menyimpan array email terpilih

        'label': _labelController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Task berhasil ditambahkan!'),
              backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Gagal menambahkan task: $e'),
              backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  _DarkStatusChip({
    required String label,
    required bool selected,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.black : const Color(0xFFE5E7EB),
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
      ),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: activeColor,
      backgroundColor: const Color(0xFF111827),
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: selected ? activeColor : const Color(0xFF263244),
          width: selected ? 1.5 : 1,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    );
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
          'Tambah Task',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveTask,
            child: Text(
              _isLoading ? 'Menyimpan...' : 'Simpan',
              style: TextStyle(
                color: _isLoading ? Colors.grey : const Color(0xFF4F46E5),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          physics: const BouncingScrollPhysics(),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nama Task
                const Text(
                  'Nama Task',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFE5E7EB),
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFF0F1A2B),
                    hintText: 'Contoh: Slicing UI Login',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF263244)),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama task tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Deskripsi Task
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
                  maxLines: 4,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFF0F1A2B),
                    hintText: 'Jelaskan detail detail pengerjaan task...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF263244)),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Label Task
                const Text(
                  'Label',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFE5E7EB),
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _labelController,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFF0F1A2B),
                    hintText: 'Contoh: Frontend, UI/UX, Backend',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF263244)),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // ✨ BAGIAN ASSIGNEE: Mengambil data memebers via StreamBuilder secara Real-time
                const Text(
                  'Assignee (Pilih Anggota Tim)',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFE5E7EB),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Hanya menampilkan rekan tim yang sudah resmi bergabung ke dalam proyek ini.',
                  style:
                      const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                ),
                const SizedBox(height: 10),

                StreamBuilder<DocumentSnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('projects')
                      .doc(widget.projectId)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData || !snapshot.data!.exists) {
                      return const Text(
                        'Memuat anggota tim...',
                        style:
                            TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                      );
                    }

                    final projectData =
                        snapshot.data!.data() as Map<String, dynamic>;
                    final List<dynamic> members = projectData['members'] ?? [];

                    if (members.isEmpty) {
                      return const Text(
                        'Belum ada anggota di proyek ini.',
                        style:
                            TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                      );
                    }

                    return Wrap(
                      spacing: 8.0,
                      runSpacing: 8.0,
                      children: members.map((dynamic memberEmail) {
                        final email = memberEmail.toString();
                        final isSelected = _selectedAssignees.contains(email);
                        final displayName = email.split('@')[0];

                        return FilterChip(
                          avatar: CircleAvatar(
                            backgroundColor: isSelected
                                ? Colors.white24
                                : const Color(0xFFEEF2FF),
                            child: Icon(Icons.person,
                                size: 14,
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF4F46E5)),
                          ),
                          label: Text(displayName,
                              style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFFE5E7EB),
                                  fontWeight: FontWeight.bold)),
                          selected: isSelected,
                          selectedColor: const Color(0xFF4F46E5),
                          checkmarkColor: Colors.white,
                          backgroundColor: const Color(0xFF0B1220),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(
                                color: isSelected
                                    ? const Color(0xFF4F46E5)
                                    : const Color(0xFFE5E7EB)),
                          ),
                          onSelected: (bool selected) {
                            setState(() {
                              if (selected) {
                                _selectedAssignees.add(email);
                              } else {
                                _selectedAssignees.remove(email);
                              }
                            });
                          },
                        );
                      }).toList(),
                    );
                  },
                ),
                const SizedBox(height: 24),

                // Status Task (Tampilan dark-elegant seperti Trello, namun bukan copy)
                const Text(
                  'Status Task',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFE5E7EB),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0B1220),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF263244)),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF000000).withOpacity(0.25),
                        blurRadius: 10,
                        offset: const Offset(0, 6),
                      )
                    ],
                  ),
                  child: Wrap(
                    spacing: 10.0,
                    runSpacing: 10.0,
                    children: [
                      _DarkStatusChip(
                        label: 'To Do',
                        selected: _selectedStatus == 'todo',
                        activeColor: const Color(0xFF8B5CF6),
                        onTap: () => setState(() => _selectedStatus = 'todo'),
                      ),
                      _DarkStatusChip(
                        label: 'In Progress',
                        selected: _selectedStatus == 'inprogress',
                        activeColor: const Color(0xFF22C55E),
                        onTap: () =>
                            setState(() => _selectedStatus = 'inprogress'),
                      ),
                      _DarkStatusChip(
                        label: 'Done',
                        selected: _selectedStatus == 'done',
                        activeColor: const Color(0xFF38BDF8),
                        onTap: () => setState(() => _selectedStatus = 'done'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Deadline Task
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
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F1A2B),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF263244)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _selectedDeadline == null
                              ? 'Pilih tanggal deadline'
                              : _formatDate(_selectedDeadline!),
                          style: TextStyle(
                            color: _selectedDeadline == null
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFFE5E7EB),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Icon(Icons.calendar_today,
                            color: Color(0xFF8B5CF6), size: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
