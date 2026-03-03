import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:markdown/markdown.dart' as md;

class ScheduleResultScreen extends StatelessWidget {
  final String scheduleResult;
  
  const ScheduleResultScreen({super.key, required this.scheduleResult});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? Colors.grey.shade900 : Colors.grey.shade50,
      
      // APP BAR WITH ACTIONS
      appBar: AppBar(
        title: const Text(
          "Hasil Jadwal Optimal",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: isDark ? Colors.white : Colors.grey.shade800,
        actions: [
          // Copy Button
          Tooltip(
            message: "Salin ke clipboard",
            child: IconButton(
              icon: const Icon(Icons.copy_outlined),
              onPressed: () => _copyToClipboard(context, scheduleResult),
            ),
          ),
          // Share Button (opsional)
          Tooltip(
            message: "Bagikan jadwal",
            child: IconButton(
              icon: const Icon(Icons.share_outlined),
              onPressed: () => _shareSchedule(context, scheduleResult),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      
      body: SafeArea(
        child: Column(
          children: [
            // INFO BANNER
            _buildInfoBanner(isDark),
            
            // MARKDOWN CONTENT AREA
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: _buildMarkdownCard(scheduleResult, primaryColor, isDark),
              ),
            ),
            
            // ACTION BUTTONS
            _buildActionButtons(context, primaryColor),
          ],
        ),
      ),
      
      // SCROLL TO TOP BUTTON (muncul saat scroll)
      floatingActionButton: _ScrollToTopButton(),
    );
  }

  Widget _buildInfoBanner(bool isDark) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark 
              ? [Colors.indigo.shade900, Colors.indigo.shade800]
              : [Colors.indigo.shade50, Colors.indigo.shade100],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.indigo.shade700 : Colors.indigo.shade200,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.indigo.withOpacity(isDark ? 0.3 : 0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.indigo.shade400,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.auto_awesome,
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              "Jadwal ini disusun otomatis oleh AI berdasarkan prioritas dan durasi tugas yang kamu input.",
              style: TextStyle(
                color: isDark ? Colors.indigo.shade100 : Colors.indigo.shade800,
                fontSize: 13,
                height: 1.4,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMarkdownCard(String content, Color primaryColor, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade800 : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : Colors.grey.shade300).withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            // Header dengan judul section
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey.shade700 : Colors.grey.shade50,
                border: Border(
                  bottom: BorderSide(
                    color: isDark ? Colors.grey.shade600 : Colors.grey.shade200,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.article_outlined, 
                    size: 18, 
                    color: primaryColor
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "Preview Jadwal",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: isDark ? Colors.grey.shade200 : Colors.grey.shade700,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    "Markdown",
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
            
            // Markdown Content dengan Custom Scrollbar
            Expanded(
              child: Scrollbar(
                thumbVisibility: true,
                radius: const Radius.circular(8),
                child: Markdown(
                  data: content,
                  selectable: true,
                  padding: const EdgeInsets.all(20),
                  shrinkWrap: true,
                  
                  // Custom Markdown Styling
                  styleSheet: MarkdownStyleSheet(
                    // Paragraph
                    p: TextStyle(
                      fontSize: 15,
                      height: 1.7,
                      color: isDark ? Colors.grey.shade200 : Colors.grey.shade800,
                    ),
                    
                    // Headings
                    h1: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: primaryColor,
                      height: 1.3,
                    ),
                    h2: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.grey.shade900,
                      height: 1.4,
                    ),
                    h3: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: primaryColor.withOpacity(0.9),
                      height: 1.4,
                    ),
                    
                    // Lists
                    listBullet: TextStyle(
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade500,
                      fontWeight: FontWeight.bold,
                    ),
                    
                    // Links
                    a: TextStyle(
                      color: primaryColor,
                      decoration: TextDecoration.none,
                      fontWeight: FontWeight.w500,
                    ),
                    
                    // Code blocks
                    code: TextStyle(
                      fontSize: 13,
                      backgroundColor: isDark 
                          ? Colors.grey.shade700 
                          : Colors.grey.shade100,
                      color: isDark ? Colors.orange.shade300 : Colors.purple.shade700,
                      fontFamily: 'monospace',
                    ),
                    codeblockDecoration: BoxDecoration(
                      color: isDark ? Colors.grey.shade700 : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark ? Colors.grey.shade600 : Colors.grey.shade200,
                      ),
                    ),
                    
                    // Blockquotes
                    blockquote: TextStyle(
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      fontStyle: FontStyle.italic,
                    ),
                    blockquoteDecoration: BoxDecoration(
                      border: Border(
                        left: BorderSide(
                          color: primaryColor.withOpacity(0.5),
                          width: 4,
                        ),
                      ),
                    ),
                    
                    // Tables
                    tableBorder: TableBorder.all(
                      color: isDark ? Colors.grey.shade600 : Colors.grey.shade300,
                      width: 1,
                    ),
                    tableHead: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: primaryColor,
                      fontSize: 14,
                    ),
                    tableBody: TextStyle(
                      color: isDark ? Colors.grey.shade200 : Colors.grey.shade700,
                      fontSize: 14,
                    ),
                    tablePadding: const EdgeInsets.all(12),
                    
                    // Horizontal rule
                    horizontalRuleDecoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: isDark ? Colors.grey.shade700 : Colors.grey.shade200,
                          width: 1,
                        ),
                      ),
                    ),
                  ),
                  
                  // Custom builders untuk elemen khusus
                  builders: {
                    'table': _TableBuilder(),
                    'checkbox': _CheckboxBuilder(),
                  },
                  
                  // Handle tap on links
                  onTapLink: (text, href, title) {
                    if (href != null) {
                      // Bisa dibuka dengan url_launcher package
                      debugPrint('Link tapped: $href');
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, Color primaryColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Secondary Button: Edit/Back
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.edit_outlined, size: 20),
              label: const Text("Edit Tugas"),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                side: BorderSide(
                  color: Theme.of(context).primaryColor.withOpacity(0.5),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Primary Button: Generate New
          Expanded(
            flex: 2,
            child: FilledButton.icon(
              onPressed: () {
                Navigator.pop(context);
                // Optional: Clear tasks di HomeScreen via callback
              },
              icon: const Icon(Icons.auto_awesome, size: 20),
              label: const Text("Buat Jadwal Baru"),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Utility: Copy to Clipboard dengan Feedback
  void _copyToClipboard(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              const Text("Jadwal berhasil disalin!"),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.green.shade600,
          duration: const Duration(seconds: 2),
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  // Utility: Share Schedule (bisa dikembangkan dengan share_plus package)
  void _shareSchedule(BuildContext context, String text) {
    // Placeholder - bisa diimplementasikan dengan share_plus package
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text("🔗 Fitur share akan segera hadir!"),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

// Custom Table Builder untuk styling tabel yang lebih baik
class _TableBuilder extends MarkdownElementBuilder {
  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    return null; // Biarkan flutter_markdown handle default
  }
}

// Custom Checkbox Builder (jika AI output mengandung task lists)
class _CheckboxBuilder extends MarkdownElementBuilder {
  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    final checked = element.attributes['checked'] == 'true';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Icon(
        checked ? Icons.check_box : Icons.check_box_outline_blank,
        size: 18,
        color: preferredStyle?.color ?? Colors.grey,
      ),
    );
  }
}

// Scroll-to-top Button yang muncul saat scroll ke bawah
class _ScrollToTopButton extends StatefulWidget {
  @override
  State<_ScrollToTopButton> createState() => _ScrollToTopButtonState();
}

class _ScrollToTopButtonState extends State<_ScrollToTopButton> {
  bool _showButton = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final show = _scrollController.position.pixels > 300;
    if (show != _showButton) {
      setState(() => _showButton = show);
    }
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _showButton ? 1 : 0,
      duration: const Duration(milliseconds: 200),
      child: AnimatedScale(
        scale: _showButton ? 1 : 0,
        duration: const Duration(milliseconds: 200),
        child: FloatingActionButton.small(
          onPressed: _scrollToTop,
          backgroundColor: Theme.of(context).primaryColor,
          child: const Icon(Icons.keyboard_arrow_up, color: Colors.white),
          tooltip: "Scroll ke atas",
        ),
      ),
    );
  }
}