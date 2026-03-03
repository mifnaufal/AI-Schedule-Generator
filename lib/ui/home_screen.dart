import 'package:flutter/material.dart';
import '../services/gemini_service.dart';
import 'schedule_result_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Map<String, dynamic>> tasks = [];
  final TextEditingController taskController = TextEditingController();
  final TextEditingController durationController = TextEditingController();
  String? priority;
  bool isLoading = false;
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    taskController.dispose();
    durationController.dispose();
    super.dispose();
  }

  void _addTask() {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() {
        tasks.add({
          "name": taskController.text.trim(),
          "priority": priority!,
          "duration": int.tryParse(durationController.text) ?? 30,
          "id": DateTime.now().millisecondsSinceEpoch,
        });
      });
      taskController.clear();
      durationController.clear();
      setState(() => priority = null);
      FocusScope.of(context).unfocus();
      
      // Feedback visual saat tugas berhasil ditambahkan
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("✅ Tugas berhasil ditambahkan!"),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.green.shade600,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _generateSchedule() async {
    if (tasks.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("⚠ Harap tambahkan tugas dulu!"),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    
    setState(() => isLoading = true);
    
    try {
      final schedule = await GeminiService.generateSchedule(tasks);
      if (!mounted) return;
      
      Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => ScheduleResultScreen(scheduleResult: schedule),
          transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
          transitionDuration: const Duration(milliseconds: 300),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("❌ Error: ${e.toString()}"),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red.shade600,
          action: SnackBarAction(
            label: "Coba Lagi",
            textColor: Colors.white,
            onPressed: () => setState(() => isLoading = false),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Color _getPriorityColor(String value) {
    switch (value) {
      case "Tinggi":
        return Colors.red.shade400;
      case "Sedang":
        return Colors.orange.shade400;
      case "Rendah":
        return Colors.green.shade400;
      default:
        return Colors.grey.shade400;
    }
  }

  IconData _getPriorityIcon(String value) {
    switch (value) {
      case "Tinggi":
        return Icons.priority_high;
      case "Sedang":
        return Icons.adjust;
      case "Rendah":
        return Icons.low_priority;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          "AI Schedule Generator",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.grey.shade800,
        actions: [
          if (tasks.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              tooltip: "Hapus Semua Tugas",
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text("Konfirmasi"),
                    content: const Text("Yakin ingin menghapus semua tugas?"),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text("Batal"),
                      ),
                      FilledButton(
                        onPressed: () {
                          setState(() => tasks.clear());
                          Navigator.pop(ctx);
                        },
                        child: const Text("Hapus"),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      
      body: SafeArea(
        child: Column(
          children: [
            // FORM INPUT SECTION
            _buildInputSection(primaryColor),
            
            // TASKS LIST HEADER
            if (tasks.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  children: [
                    Text(
                      "Daftar Tugas",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        "${tasks.length} ${tasks.length == 1 ? 'tugas' : 'tugas'}",
                        style: TextStyle(
                          color: primaryColor,
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            // TASKS LIST
            Expanded(
              child: tasks.isEmpty
                  ? _buildEmptyState()
                  : _buildTasksList(),
            ),
          ],
        ),
      ),
      
      // FLOATING ACTION BUTTON
      floatingActionButton: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: isLoading ? BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.4),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ) : null,
        child: FloatingActionButton.extended(
          onPressed: isLoading ? null : _generateSchedule,
          backgroundColor: primaryColor,
          icon: isLoading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
              : const Icon(Icons.auto_awesome, size: 24),
          label: Text(
            isLoading ? "Memproses..." : "Buat Jadwal AI",
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          tooltip: isLoading ? "Sedang memproses dengan AI..." : "Generate jadwal otomatis",
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildInputSection(Color primaryColor) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Colors.grey.shade50],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Tambah Tugas Baru",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Isi detail tugas untuk dijadwalkan oleh AI",
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade500,
                ),
              ),
              const SizedBox(height: 20),
              
              // Task Name Input
              TextFormField(
                controller: taskController,
                decoration: InputDecoration(
                  labelText: "Nama Tugas",
                  hintText: "Contoh: Belajar Flutter, Meeting tim...",
                  prefixIcon: Icon(Icons.task_alt_outlined, color: primaryColor),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: primaryColor, width: 2),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                ),
                validator: (val) => val?.isEmpty ?? true 
                    ? "Nama tugas tidak boleh kosong" 
                    : null,
                textCapitalization: TextCapitalization.sentences,
              ),
              
              const SizedBox(height: 16),
              
              // Duration & Priority Row
              Row(
                children: [
                  // Duration Input
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: durationController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: "Durasi",
                        hintText: "Menit",
                        prefixIcon: Icon(Icons.timer_outlined, color: primaryColor),
                        suffixText: "mnt",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: primaryColor, width: 2),
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                      validator: (val) {
                        if (val?.isEmpty ?? true) return "Wajib diisi";
                        if (int.tryParse(val!) == null) return "Angka saja";
                        if (int.parse(val) < 1) return "Minimal 1 menit";
                        return null;
                      },
                    ),
                  ),
                  
                  const SizedBox(width: 12),
                  
                  // Priority Dropdown
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<String>(
                      value: priority,
                      decoration: InputDecoration(
                        labelText: "Prioritas",
                        prefixIcon: Icon(Icons.flag_outlined, color: primaryColor),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: primaryColor, width: 2),
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 0,
                        ),
                      ),
                      items: ["Tinggi", "Sedang", "Rendah"]
                          .map((e) => DropdownMenuItem(
                                value: e,
                                child: Row(
                                  children: [
                                    Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        color: _getPriorityColor(e),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(e),
                                  ],
                                ),
                              ))
                          .toList(),
                      onChanged: (val) => setState(() => priority = val),
                      validator: (val) => val == null ? "Pilih prioritas" : null,
                      isExpanded: true,
                      icon: Icon(Icons.arrow_drop_down, color: primaryColor),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Add Button
              SizedBox(
                height: 52,
                child: FilledButton.icon(
                  onPressed: _addTask,
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text(
                    "Tambah ke Daftar",
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.playlist_add_check_circle_outlined,
                size: 64,
                color: Colors.grey.shade400,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "Belum ada tugas",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Tambahkan tugas di atas untuk mulai membuat jadwal dengan AI",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lightbulb_outline, 
                    size: 18, 
                    color: Colors.amber.shade700
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "Tips: Mulai dengan 3-5 tugas dulu",
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTasksList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        final taskName = task['name']?.toString() ?? '';
        final taskPriority = task['priority']?.toString() ?? '';
        final taskDuration = task['duration'] ?? 0;
        
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Dismissible(
            key: Key(task['id']?.toString() ?? taskName + index.toString()),
            background: Container(
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.only(left: 24),
              child: const Icon(Icons.delete_outline, color: Colors.red),
            ),
            secondaryBackground: Container(
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 24),
              child: const Icon(Icons.delete_outline, color: Colors.red),
            ),
            direction: DismissDirection.endToStart,
            confirmDismiss: (_) async {
              return await showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text("Hapus Tugas?"),
                  content: const Text("Tugas ini akan dihapus permanen."),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text("Batal"),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.red.shade400,
                      ),
                      child: const Text("Hapus"),
                    ),
                  ],
                ),
              );
            },
            onDismissed: (_) {
              setState(() => tasks.removeAt(index));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text("🗑️ Tugas dihapus"),
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 2),
                  action: SnackBarAction(
                    label: "Undo",
                    textColor: Theme.of(context).primaryColor,
                    onPressed: () {
                      setState(() {
                        tasks.insert(index, {
                          "name": taskName,
                          "priority": taskPriority,
                          "duration": taskDuration,
                          "id": DateTime.now().millisecondsSinceEpoch,
                        });
                      });
                    },
                  ),
                ),
              );
            },
            child: Card(
              elevation: 2,
              shadowColor: Colors.grey.shade300,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  // Optional: Show task details or edit
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("📝 $taskName"),
                      behavior: SnackBarBehavior.floating,
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      // Priority Indicator
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _getPriorityColor(taskPriority).withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _getPriorityIcon(taskPriority),
                          color: _getPriorityColor(taskPriority),
                          size: 20,
                        ),
                      ),
                      
                      const SizedBox(width: 16),
                      
                      // Task Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              taskName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                height: 1.3,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Chip(
                                  label: Text(
                                    "$taskDuration mnt",
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  backgroundColor: Colors.grey.shade100,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 0,
                                  ),
                                  materialTapTargetSize: 
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getPriorityColor(taskPriority)
                                        .withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    taskPriority,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: _getPriorityColor(taskPriority),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      
                      // Delete Button
                      IconButton(
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color: Colors.grey.shade400,
                        ),
                        onPressed: () {
                          setState(() => tasks.removeAt(index));
                        },
                        tooltip: "Hapus tugas",
                        constraints: const BoxConstraints(
                          minWidth: 40,
                          minHeight: 40,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}