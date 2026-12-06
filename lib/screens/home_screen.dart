import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/note_model.dart';
import '../widgets/note_card.dart';
import 'note_editor_screen.dart';

// ---------------------------------------------------------------------------
// HOME SCREEN
// ---------------------------------------------------------------------------
class HomeScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final bool isDarkMode;

  const HomeScreen({
    super.key,
    required this.onToggleTheme,
    required this.isDarkMode,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'Semua';
  bool _isGridView = true;

  late List<Note> _notes;

  @override
  void initState() {
    super.initState();
    _notes = [
      Note(
        id: '1',
        title: '💡 Ide Proyek Aplikasi Baru',
        content:
            '☑ Text Editor fleksibel & responsif\n☑ Pilihan font estetik (Poppins, Caveat, Fira Code)\n☐ Panel simbol matematika, panah & emoji\n☐ Desain modern & warna kartu pastel\nFitur utama yang wajib ada:\n★ Jangan lupa uji responsivitas di smartphone!',
        checklist: [],
        fontFamily: 'Caveat',
        fontSize: 18,
        colorIndex: 0,
        category: 'Ide',
        isPinned: true,
        updatedAt: DateTime.now().subtract(const Duration(minutes: 25)),
      ),
      Note(
        id: '2',
        title: '📐 Rumus & Simbol Matematika',
        content:
            'Kumpulan formula penting:\n• Keliling lingkaran: K = 2 × π × r\n• Luas: L = π × r² (di mana π ≈ 3.14159)\n• Batas integral: ∫ f(x) dx ≤ ∑ [a..b]\n• Estimasi margin error: ± 0.05%\n• Suhu normal tubuh: 36.5°C ~ 37.2°C',
        checklist: [],
        fontFamily: 'Fira Code',
        fontSize: 15,
        colorIndex: 3,
        category: 'Belajar',
        isPinned: true,
        updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      Note(
        id: '3',
        title: '✨ Rencana Mingguan',
        content:
            'Target dan agenda penting minggu ini:\n☑ Selesaikan modul presentasi\n☐ Diskusi tim jam 14:00 WIB\n☐ Anggaran belanja bulanan: Rp 1.500.000\n☐ Olahraga jogging sore 30 menit',
        checklist: [],
        fontFamily: 'Poppins',
        fontSize: 16,
        colorIndex: 1,
        category: 'Pribadi',
        isPinned: false,
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _addOrUpdateNote(Note note) {
    setState(() {
      final index = _notes.indexWhere((n) => n.id == note.id);
      if (index >= 0) {
        _notes[index] = note;
      } else {
        _notes.insert(0, note);
      }
    });
  }

  void _deleteNote(String id) {
    setState(() {
      _notes.removeWhere((n) => n.id == id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Catatan berhasil dihapus'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _togglePin(Note note) {
    setState(() {
      final index = _notes.indexWhere((n) => n.id == note.id);
      if (index >= 0) {
        _notes[index] = note.copyWith(isPinned: !note.isPinned);
      }
    });
  }

  void _toggleCardChecklistItem(Note note, ChecklistItem item) {
    setState(() {
      item.isDone = !item.isDone;
      note.updatedAt = DateTime.now();
    });
    HapticFeedback.lightImpact();
  }

  void _toggleCardContentLine(Note note, int lineIndex) {
    final lines = note.content.split('\n');
    if (lineIndex < 0 || lineIndex >= lines.length) return;

    final line = lines[lineIndex];
    if (line.startsWith('☐ ')) {
      lines[lineIndex] = '☑ ${line.substring(2)}';
    } else if (line.startsWith('☑ ')) {
      lines[lineIndex] = '☐ ${line.substring(2)}';
    } else {
      return;
    }

    setState(() {
      final index = _notes.indexWhere((n) => n.id == note.id);
      if (index >= 0) {
        _notes[index] = note.copyWith(
          content: lines.join('\n'),
          updatedAt: DateTime.now(),
        );
      }
    });
    HapticFeedback.lightImpact();
  }

  List<Note> get _filteredNotes {
    final query = _searchController.text.trim().toLowerCase();
    return _notes.where((note) {
      final matchTitle = note.title.toLowerCase().contains(query);
      final matchContent = note.content.toLowerCase().contains(query);
      final matchChecklist =
          note.checklist.any((item) => item.text.toLowerCase().contains(query));

      final matchQuery =
          query.isEmpty || matchTitle || matchContent || matchChecklist;
      final matchCategory =
          _selectedCategory == 'Semua' || note.category == _selectedCategory;
      return matchQuery && matchCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final filtered = _filteredNotes;
    final pinnedNotes = filtered.where((n) => n.isPinned).toList();
    final otherNotes = filtered.where((n) => !n.isPinned).toList();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            // Top App Bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF8B5CF6), Color(0xFF6366F1)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color:
                                const Color(0xFF8B5CF6).withValues(alpha: 0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: const Icon(
                        Icons.edit_note_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'My Note',
                            style: GoogleFonts.poppins(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              letterSpacing: -0.5,
                            ),
                          ),
                          Text(
                            '${_notes.length} catatan tersimpan',
                            style: TextStyle(
                              fontSize: 12,
                              color:
                                  isDark ? Colors.grey[400] : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton.filledTonal(
                      onPressed: () {
                        setState(() {
                          _isGridView = !_isGridView;
                        });
                      },
                      icon: Icon(
                        _isGridView
                            ? Icons.view_agenda_outlined
                            : Icons.grid_view_rounded,
                        size: 20,
                      ),
                      tooltip: _isGridView ? 'Tampilan List' : 'Tampilan Grid',
                    ),
                    const SizedBox(width: 6),
                    IconButton.filledTonal(
                      onPressed: widget.onToggleTheme,
                      icon: Icon(
                        widget.isDarkMode
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                        size: 20,
                      ),
                      tooltip:
                          widget.isDarkMode ? 'Mode Terang' : 'Mode Gelap',
                    ),
                  ],
                ),
              ),
            ),

            // Search Bar
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E212B) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Cari catatan, tugas, simbol...',
                      hintStyle: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.grey[500] : Colors.grey[400],
                      ),
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Category Chips
            SliverToBoxAdapter(
              child: SizedBox(
                height: 48,
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: noteCategories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = noteCategories[index];
                    final isSelected = _selectedCategory == cat;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: isSelected,
                      onSelected: (val) {
                        if (val) {
                          setState(() {
                            _selectedCategory = cat;
                          });
                        }
                      },
                      labelStyle: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected
                            ? Colors.white
                            : (isDark ? Colors.grey[300] : Colors.grey[700]),
                      ),
                      selectedColor: const Color(0xFF8B5CF6),
                      backgroundColor:
                          isDark ? const Color(0xFF1E212B) : Colors.white,
                      side: BorderSide(
                        color: isSelected
                            ? Colors.transparent
                            : (isDark
                                ? Colors.grey[800]!
                                : Colors.grey[200]!),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      showCheckmark: false,
                    );
                  },
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 12)),

            // Empty State
            if (filtered.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF8B5CF6).withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.note_alt_outlined,
                            size: 64,
                            color: Color(0xFF8B5CF6),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          _searchController.text.isNotEmpty
                              ? 'Tidak ada catatan yang cocok'
                              : 'Belum Ada Catatan',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _searchController.text.isNotEmpty
                              ? 'Coba gunakan kata kunci pencarian yang lain'
                              : 'Tekan tombol + di bawah untuk mulai menulis catatan & checklist interaktif!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color:
                                isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else ...[
              // PINNED NOTES
              if (pinnedNotes.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.push_pin_rounded,
                          size: 16,
                          color: Color(0xFF8B5CF6),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'DISEMATKAN (${pinnedNotes.length})',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                            color: Color(0xFF8B5CF6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _buildNotesList(pinnedNotes, isDark),
              ],

              // OTHER NOTES
              if (otherNotes.isNotEmpty) ...[
                if (pinnedNotes.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                      child: Text(
                        'CATATAN LAINNYA (${otherNotes.length})',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                    ),
                  ),
                _buildNotesList(otherNotes, isDark),
              ],

              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(null),
        backgroundColor: const Color(0xFF8B5CF6),
        foregroundColor: Colors.white,
        elevation: 4,
        icon: const Icon(Icons.add_rounded, size: 24),
        label: const Text(
          'Catatan Baru',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ),
    );
  }

  Widget _buildNotesList(List<Note> notes, bool isDark) {
    if (_isGridView) {
      return SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 255,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) => _buildNoteCard(notes[index], isDark),
            childCount: notes.length,
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SizedBox(
              height: 215,
              child: _buildNoteCard(
                notes[index],
                isDark,
                isWide: true,
              ),
            ),
          ),
          childCount: notes.length,
        ),
      ),
    );
  }

  Widget _buildNoteCard(Note note, bool isDark, {bool isWide = false}) {
    return NoteCard(
      note: note,
      isDark: isDark,
      isWide: isWide,
      onTap: () => _openEditor(note),
      onTogglePin: () => _togglePin(note),
      onToggleChecklistItem: (item) => _toggleCardChecklistItem(note, item),
      onToggleContentLine: (lineIdx) => _toggleCardContentLine(note, lineIdx),
    );
  }

  void _openEditor(Note? note) async {
    final result = await Navigator.push<NoteAction>(
      context,
      MaterialPageRoute(
        builder: (context) => NoteEditorScreen(
          note: note,
          onSave: _addOrUpdateNote,
          onDelete: _deleteNote,
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {});
    }
  }
}