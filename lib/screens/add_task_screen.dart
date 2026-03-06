import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../theme.dart';

class AddTaskScreen extends StatefulWidget {
  final Task? editTask;

  const AddTaskScreen({super.key, this.editTask});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late TaskCategory _category;
  late TaskPriority _priority;
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  bool get _isEditing => widget.editTask != null;

  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.editTask?.title ?? '');
    _descController =
        TextEditingController(text: widget.editTask?.description ?? '');
    _category = widget.editTask?.category ?? TaskCategory.pekerjaan;
    _priority = widget.editTask?.priority ?? TaskPriority.medium;

    _animController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    ));

    _animController.forward();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _save() {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Judul tugas tidak boleh kosong'),
          backgroundColor: AppTheme.accentPink,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    final task = Task(
      id: widget.editTask?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      category: _category,
      priority: _priority,
      isCompleted: widget.editTask?.isCompleted ?? false,
      createdAt: widget.editTask?.createdAt,
    );

    Navigator.pop(context, task);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_rounded,
                            color: AppTheme.textPrimary),
                        style: IconButton.styleFrom(
                          backgroundColor: AppTheme.cardDark,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        _isEditing ? 'Edit Tugas' : 'Tugas Baru',
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                // Form
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        const _SectionLabel(text: 'Judul'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _titleController,
                          style:
                              const TextStyle(color: AppTheme.textPrimary),
                          decoration: const InputDecoration(
                            hintText: 'Apa yang perlu dikerjakan?',
                            prefixIcon: Icon(Icons.edit_rounded,
                                color: AppTheme.accentPurple),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Description
                        const _SectionLabel(text: 'Deskripsi (Opsional)'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _descController,
                          style:
                              const TextStyle(color: AppTheme.textPrimary),
                          maxLines: 3,
                          decoration: const InputDecoration(
                            hintText: 'Tambahkan detail...',
                            prefixIcon: Padding(
                              padding: EdgeInsets.only(bottom: 48),
                              child: Icon(Icons.notes_rounded,
                                  color: AppTheme.accentCyan),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Category
                        const _SectionLabel(text: 'Kategori'),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: TaskCategory.values.map((cat) {
                            final selected = _category == cat;
                            return GestureDetector(
                              onTap: () => setState(() => _category = cat),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? cat.color.withValues(alpha: 0.2)
                                      : AppTheme.cardDark,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: selected
                                        ? cat.color
                                        : const Color(0xFF2D2A5E),
                                    width: selected ? 2 : 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(cat.icon,
                                        color:
                                            selected ? cat.color : AppTheme.textMuted,
                                        size: 18),
                                    const SizedBox(width: 6),
                                    Text(
                                      cat.label,
                                      style: TextStyle(
                                        color: selected
                                            ? cat.color
                                            : AppTheme.textSecondary,
                                        fontWeight: selected
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 24),

                        // Priority
                        const _SectionLabel(text: 'Prioritas'),
                        const SizedBox(height: 12),
                        Row(
                          children: TaskPriority.values.map((p) {
                            final selected = _priority == p;
                            return Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _priority = p),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin: EdgeInsets.only(
                                      right: p != TaskPriority.low ? 10 : 0),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? p.color.withValues(alpha: 0.15)
                                        : AppTheme.cardDark,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: selected
                                          ? p.color
                                          : const Color(0xFF2D2A5E),
                                      width: selected ? 2 : 1,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(p.icon,
                                          color: selected
                                              ? p.color
                                              : AppTheme.textMuted,
                                          size: 22),
                                      const SizedBox(height: 4),
                                      Text(
                                        p.label,
                                        style: TextStyle(
                                          color: selected
                                              ? p.color
                                              : AppTheme.textSecondary,
                                          fontSize: 12,
                                          fontWeight: selected
                                              ? FontWeight.w600
                                              : FontWeight.normal,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 40),

                        // Save Button
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _save,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.accentPurple,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                              elevation: 8,
                              shadowColor:
                                  AppTheme.accentPurple.withValues(alpha: 0.4),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                    _isEditing
                                        ? Icons.save_rounded
                                        : Icons.add_rounded,
                                    size: 22),
                                const SizedBox(width: 8),
                                Text(
                                  _isEditing ? 'Simpan Perubahan' : 'Tambah Tugas',
                                  style: const TextStyle(
                                    fontSize: 16,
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppTheme.textSecondary,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    );
  }
}
