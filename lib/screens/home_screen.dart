import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../theme.dart';
import '../widgets/stat_card.dart';
import '../widgets/task_card.dart';
import 'add_task_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final List<Task> _tasks = [];
  String _selectedCategory = 'Semua';
  late AnimationController _fabController;
  late Animation<double> _fabScale;

  final List<String> _categories = [
    'Semua',
    'Pekerjaan',
    'Pribadi',
    'Belajar',
    'Belanja',
    'Lainnya',
  ];

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fabScale = CurvedAnimation(
      parent: _fabController,
      curve: Curves.elasticOut,
    );
    _fabController.forward();

    // Add sample tasks
    _tasks.addAll([
      Task(
        id: '1',
        title: 'Desain UI aplikasi',
        description: 'Membuat mockup desain untuk halaman utama',
        category: TaskCategory.pekerjaan,
        priority: TaskPriority.high,
      ),
      Task(
        id: '2',
        title: 'Belajar Flutter',
        description: 'Menyelesaikan tutorial animasi Flutter',
        category: TaskCategory.belajar,
        priority: TaskPriority.medium,
      ),
      Task(
        id: '3',
        title: 'Belanja bulanan',
        description: 'Beli sayuran, buah, dan kebutuhan dapur',
        category: TaskCategory.belanja,
        priority: TaskPriority.low,
      ),
      Task(
        id: '4',
        title: 'Olahraga pagi',
        description: 'Jogging 30 menit di taman',
        category: TaskCategory.pribadi,
        priority: TaskPriority.medium,
        isCompleted: true,
      ),
    ]);
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  List<Task> get _filteredTasks {
    if (_selectedCategory == 'Semua') return _tasks;
    return _tasks
        .where((t) => t.category.label == _selectedCategory)
        .toList();
  }

  int get _completedCount => _tasks.where((t) => t.isCompleted).length;
  int get _pendingCount => _tasks.where((t) => !t.isCompleted).length;

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Selamat Pagi';
    if (hour < 17) return 'Selamat Siang';
    return 'Selamat Malam';
  }

  void _addTask() async {
    final task = await Navigator.push<Task>(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const AddTaskScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );

    if (task != null) {
      setState(() => _tasks.add(task));
    }
  }

  void _editTask(Task task) async {
    final edited = await Navigator.push<Task>(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            AddTaskScreen(editTask: task),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );

    if (edited != null) {
      setState(() {
        final index = _tasks.indexWhere((t) => t.id == edited.id);
        if (index != -1) _tasks[index] = edited;
      });
    }
  }

  void _showDeleteCompletedDialog(Task task) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.cardDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Color(0xFF2D2A5E), width: 1),
          ),
          icon: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.accentGreen.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              color: AppTheme.accentGreen,
              size: 40,
            ),
          ),
          title: const Text(
            'Tugas Selesai! 🎉',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '"${task.title}" telah diselesaikan.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Apakah kamu ingin menghapus tugas ini agar tidak menumpuk?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          actions: [
            Row(
              children: [
                // Tombol Simpan
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: Color(0xFF2D2A5E), width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Simpan',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Tombol Hapus
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      setState(() => _tasks.remove(task));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '✅ "${task.title}" telah dihapus',
                            style: const TextStyle(color: AppTheme.textPrimary),
                          ),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          backgroundColor: AppTheme.cardDark,
                          action: SnackBarAction(
                            label: 'Batal',
                            textColor: AppTheme.accentCyan,
                            onPressed: () {
                              setState(() {
                                task.isCompleted = true;
                                _tasks.add(task);
                              });
                            },
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: const Color(0xFFEF4444),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.delete_rounded, size: 18),
                        SizedBox(width: 6),
                        Text(
                          'Hapus',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$_greeting 👋',
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Tugas Hari Ini',
                              style: TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.cardDark,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                                color: const Color(0xFF2D2A5E), width: 1),
                          ),
                          child: const Icon(Icons.calendar_today_rounded,
                              color: AppTheme.accentPurple, size: 22),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Stats
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            label: 'Total Tugas',
                            value: '${_tasks.length}',
                            icon: Icons.assignment_rounded,
                            gradient: AppTheme.primaryGradient,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatCard(
                            label: 'Selesai',
                            value: '$_completedCount',
                            icon: Icons.check_circle_rounded,
                            gradient: AppTheme.cyanGradient,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatCard(
                            label: 'Tertunda',
                            value: '$_pendingCount',
                            icon: Icons.pending_actions_rounded,
                            gradient: AppTheme.pinkGradient,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Category Filter
                    SizedBox(
                      height: 42,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _categories.length,
                        itemBuilder: (context, index) {
                          final cat = _categories[index];
                          final selected = _selectedCategory == cat;
                          final color =
                              AppTheme.categoryColors[cat] ?? AppTheme.accentPurple;
                          return GestureDetector(
                            onTap: () =>
                                setState(() => _selectedCategory = cat),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              margin: const EdgeInsets.only(right: 10),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: selected
                                    ? color.withValues(alpha: 0.2)
                                    : AppTheme.cardDark,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color:
                                      selected ? color : const Color(0xFF2D2A5E),
                                  width: selected ? 2 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    AppTheme.categoryIcons[cat] ??
                                        Icons.grid_view_rounded,
                                    color: selected ? color : AppTheme.textMuted,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    cat,
                                    style: TextStyle(
                                      color: selected
                                          ? color
                                          : AppTheme.textSecondary,
                                      fontSize: 13,
                                      fontWeight: selected
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // Task List
            _filteredTasks.isEmpty
                ? SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.inbox_rounded,
                              color: AppTheme.textMuted.withValues(alpha: 0.5),
                              size: 64),
                          const SizedBox(height: 16),
                          Text(
                            _selectedCategory == 'Semua'
                                ? 'Belum ada tugas'
                                : 'Tidak ada tugas $_selectedCategory',
                            style: const TextStyle(
                              color: AppTheme.textMuted,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Tap + untuk menambah tugas baru',
                            style: TextStyle(
                              color: AppTheme.textMuted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final task = _filteredTasks[index];
                          return TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: 1),
                            duration: Duration(
                                milliseconds: 300 + (index * 80)),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, child) {
                              return Opacity(
                                opacity: value.clamp(0.0, 1.0),
                                child: Transform.translate(
                                  offset: Offset(0, 20 * (1 - value)),
                                  child: child,
                                ),
                              );
                            },
                            child: TaskCard(
                              task: task,
                              onToggle: () {
                                if (!task.isCompleted) {
                                  // Task sedang diselesaikan → tandai selesai lalu tampilkan dialog hapus
                                  setState(() {
                                    task.isCompleted = true;
                                  });
                                  _showDeleteCompletedDialog(task);
                                } else {
                                  // Task sudah selesai → toggle kembali ke belum selesai
                                  setState(() {
                                    task.isCompleted = false;
                                  });
                                }
                              },
                              onDelete: () {
                                setState(() => _tasks.remove(task));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('${task.title} dihapus'),
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12)),
                                    backgroundColor: AppTheme.cardDark,
                                    action: SnackBarAction(
                                      label: 'Batal',
                                      textColor: AppTheme.accentCyan,
                                      onPressed: () {
                                        setState(() => _tasks.add(task));
                                      },
                                    ),
                                  ),
                                );
                              },
                              onTap: () => _editTask(task),
                            ),
                          );
                        },
                        childCount: _filteredTasks.length,
                      ),
                    ),
                  ),

            // Bottom spacing
            const SliverToBoxAdapter(
              child: SizedBox(height: 100),
            ),
          ],
        ),
      ),
      floatingActionButton: ScaleTransition(
        scale: _fabScale,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: AppTheme.primaryGradient,
            boxShadow: [
              BoxShadow(
                color: AppTheme.accentPurple.withValues(alpha: 0.4),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: FloatingActionButton(
            onPressed: _addTask,
            backgroundColor: Colors.transparent,
            elevation: 0,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: const Icon(Icons.add_rounded, size: 30),
          ),
        ),
      ),
    );
  }
}
