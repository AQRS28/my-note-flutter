import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/note_model.dart';
import '../utils/note_helpers.dart';
import '../widgets/symbol_picker_sheet.dart';

// Model internal untuk memisahkan baris teks biasa dan baris ceklis dalam 1 alur tulisan
class _EditorLine {
  bool isChecklist;
  bool isDone;
  TextEditingController controller;
  FocusNode focusNode;

  _EditorLine({
    this.isChecklist = false,
    this.isDone = false,
    String text = '',
  })  : controller = TextEditingController(text: text),
        focusNode = FocusNode();

  void dispose() {
    controller.dispose();
    focusNode.dispose();
  }
}

// ---------------------------------------------------------------------------
// NOTE EDITOR SCREEN (BLOCK-BASED UNIFIED EDITOR WITH NATIVE CHECKBOX UI)
// ---------------------------------------------------------------------------
class NoteEditorScreen extends StatefulWidget {
  final Note? note;
  final Function(Note note) onSave;
  final Function(String id) onDelete;

  const NoteEditorScreen({
    super.key,
    this.note,
    required this.onSave,
    required this.onDelete,
  });

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late TextEditingController _titleController;
  late ScrollController _scrollController;

  late String _fontFamily;
  late double _fontSize;
  late int _colorIndex;
  late String _category;
  late bool _isPinned;
  late String _id;

  final List<_EditorLine> _lines = [];
  int _activeLineIndex = 0;

  final List<String> _availableFonts = [
    'Poppins',
    'Caveat',
    'Merriweather',
    'Fira Code',
    'Pacifico',
    'Montserrat',
    'Playfair Display',
    'Dancing Script',
    'Roboto',
  ];

  @override
  void initState() {
    super.initState();
    final n = widget.note;
    _id = n?.id ?? DateTime.now().millisecondsSinceEpoch.toString();
    _titleController = TextEditingController(text: n?.title ?? '');
    _scrollController = ScrollController();

    _fontFamily = n?.fontFamily ?? 'Poppins';
    _fontSize = n?.fontSize ?? 16.0;
    _colorIndex = n?.colorIndex ?? 0;
    _category = n?.category ?? 'Pribadi';
    _isPinned = n?.isPinned ?? false;

    _parseInitialContent(n);
  }

  // Memuat catatan lama (baik format lama maupun format baris baru) ke dalam _lines
  void _parseInitialContent(Note? n) {
    if (n != null && n.checklist.isNotEmpty) {
      for (final item in n.checklist) {
        _addLineObject(
          isChecklist: true,
          isDone: item.isDone,
          text: item.text,
        );
      }
    }

    final rawContent = n?.content ?? '';
    if (rawContent.isNotEmpty) {
      final splitLines = rawContent.split('\n');
      for (final rawLine in splitLines) {
        if (rawLine.startsWith('☐ ')) {
          _addLineObject(
            isChecklist: true,
            isDone: false,
            text: rawLine.substring(2),
          );
        } else if (rawLine.startsWith('☑ ')) {
          _addLineObject(
            isChecklist: true,
            isDone: true,
            text: rawLine.substring(2),
          );
        } else {
          _addLineObject(
            isChecklist: false,
            isDone: false,
            text: rawLine,
          );
        }
      }
    }

    if (_lines.isEmpty) {
      _addLineObject(isChecklist: false, text: '');
    }
  }

  _EditorLine _addLineObject({
    bool isChecklist = false,
    bool isDone = false,
    String text = '',
    int? insertAt,
  }) {
    final line = _EditorLine(
      isChecklist: isChecklist,
      isDone: isDone,
      text: text,
    );

    line.focusNode.addListener(() {
      if (line.focusNode.hasFocus) {
        final idx = _lines.indexOf(line);
        if (idx != -1) {
          _activeLineIndex = idx;
        }
      }
    });

    line.controller.addListener(() {
      setState(() {});
    });

    if (insertAt != null && insertAt >= 0 && insertAt <= _lines.length) {
      _lines.insert(insertAt, line);
    } else {
      _lines.add(line);
    }
    return line;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _scrollController.dispose();
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  // Tombol "+ Kotak Ceklis": Mengubah baris tempat kursor berada menjadi baris ceklis (atau sebaliknya)
  void _toggleChecklistOnActiveLine() {
    if (_lines.isEmpty) {
      final newLine = _addLineObject(isChecklist: true);
      newLine.focusNode.requestFocus();
      setState(() {});
      return;
    }

    final targetIndex = _activeLineIndex.clamp(0, _lines.length - 1);
    setState(() {
      final line = _lines[targetIndex];
      line.isChecklist = !line.isChecklist;
      if (!line.isChecklist) {
        line.isDone = false;
      }
    });

    _lines[targetIndex].focusNode.requestFocus();
    HapticFeedback.lightImpact();
  }

  // Menangani penekanan tombol Enter di dalam baris tulisan
  void _handleLineChanged(int index, String value) {
    if (!value.contains('\n')) return;

    final currentLine = _lines[index];
    final parts = value.split('\n');
    final beforeEnter = parts.first;
    final afterEnter = parts.sublist(1).join('\n');

    // Jika baris ceklis kosong lalu user menekan Enter -> ubah jadi teks biasa (seperti Google Keep)
    if (currentLine.isChecklist &&
        beforeEnter.trim().isEmpty &&
        afterEnter.isEmpty) {
      setState(() {
        currentLine.controller.text = '';
        currentLine.isChecklist = false;
        currentLine.isDone = false;
      });
      return;
    }

    setState(() {
      currentLine.controller.text = beforeEnter;
      currentLine.controller.selection =
          TextSelection.collapsed(offset: beforeEnter.length);

      // Baris baru di bawahnya otomatis mewarisi status ceklis baris sebelumnya
      final nextLine = _addLineObject(
        isChecklist: currentLine.isChecklist,
        isDone: false,
        text: afterEnter,
        insertAt: index + 1,
      );

      WidgetsBinding.instance.addPostFrameCallback((_) {
        nextLine.focusNode.requestFocus();
        nextLine.controller.selection = const TextSelection.collapsed(offset: 0);
      });
    });
  }

  void _insertTextAtCursor(String textToInsert) {
    if (_lines.isEmpty) return;
    final index = _activeLineIndex.clamp(0, _lines.length - 1);
    final controller = _lines[index].controller;
    final text = controller.text;
    final selection = controller.selection;

    if (selection.isValid && selection.start >= 0) {
      final start = selection.start;
      final end = selection.end;
      final newText = text.replaceRange(start, end, textToInsert);
      controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: start + textToInsert.length),
      );
    } else {
      final newText = text + textToInsert;
      controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: newText.length),
      );
    }
    _lines[index].focusNode.requestFocus();
  }

  String _serializeContent() {
    return _lines.map((line) {
      final txt = line.controller.text;
      if (line.isChecklist) {
        return '${line.isDone ? '☑' : '☐'} $txt';
      }
      return txt;
    }).join('\n');
  }

  void _saveNote() {
    final title = _titleController.text.trim();
    final serialized = _serializeContent().trim();

    if (title.isEmpty && serialized.isEmpty) {
      Navigator.pop(context);
      return;
    }

    final savedNote = Note(
      id: _id,
      title: title.isEmpty ? 'Tanpa Judul' : title,
      content: serialized,
      checklist: const [],
      fontFamily: _fontFamily,
      fontSize: _fontSize,
      colorIndex: _colorIndex,
      category: _category,
      isPinned: _isPinned,
      updatedAt: DateTime.now(),
    );

    widget.onSave(savedNote);
    Navigator.pop(context, NoteAction.saved);
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Catatan?'),
        content: const Text(
            'Catatan ini akan dihapus secara permanen dan tidak bisa dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.redAccent,
            ),
            onPressed: () {
              Navigator.pop(context);
              widget.onDelete(_id);
              Navigator.pop(context, NoteAction.deleted);
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _showFontPickerModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          height: 480,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E212B) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
                child: Row(
                  children: [
                    const Icon(Icons.font_download_rounded,
                        color: Color(0xFF8B5CF6)),
                    const SizedBox(width: 10),
                    const Text(
                      'Pilih Jenis Font',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    Text(
                      'Aktif: $_fontFamily',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: _availableFonts.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final font = _availableFonts[index];
                    final isSelected = font == _fontFamily;

                    return InkWell(
                      onTap: () {
                        setState(() {
                          _fontFamily = font;
                        });
                        Navigator.pop(context);
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF8B5CF6).withValues(alpha: 0.12)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF8B5CF6)
                                : Colors.grey.withValues(alpha: 0.15),
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    font,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'The quick brown fox jumps over the lazy dog',
                                    style: getCustomTextStyle(
                                      font,
                                      fontSize: 14,
                                      color: isDark
                                          ? Colors.grey[300]
                                          : Colors.grey[700],
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              const Icon(
                                Icons.check_circle_rounded,
                                color: Color(0xFF8B5CF6),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSymbolPickerModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return SymbolPickerSheet(
          onSymbolSelected: (symbol) {
            _insertTextAtCursor(symbol);
          },
        );
      },
    );
  }

  void _showColorPickerModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E212B) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Warna Tema Catatan',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 70,
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  scrollDirection: Axis.horizontal,
                  itemCount: notePalettes.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 14),
                  itemBuilder: (context, index) {
                    final palette = notePalettes[index];
                    final isSelected = index == _colorIndex;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _colorIndex = index;
                        });
                        Navigator.pop(context);
                      },
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: isDark ? palette.darkColor : palette.lightColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? palette.accentColor
                                : Colors.grey.withValues(alpha: 0.3),
                            width: isSelected ? 3 : 1,
                          ),
                          boxShadow: [
                            if (isSelected)
                              BoxShadow(
                                color:
                                    palette.accentColor.withValues(alpha: 0.4),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              )
                          ],
                        ),
                        child: isSelected
                            ? Icon(Icons.check_rounded,
                                color: palette.accentColor, size: 24)
                            : null,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _copyNoteToClipboard() {
    final buffer = StringBuffer();
    if (_titleController.text.trim().isNotEmpty) {
      buffer.writeln(_titleController.text.trim());
      buffer.writeln();
    }
    final content = _serializeContent().trim();
    if (content.isNotEmpty) {
      buffer.writeln(content);
    }

    Clipboard.setData(ClipboardData(text: buffer.toString().trim()));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Text('Catatan berhasil disalin!'),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = notePalettes[_colorIndex % notePalettes.length];
    final screenBg = isDark ? palette.darkColor : palette.lightColor;

    // Word & Char Count dari semua baris
    final rawPlainText = _lines.map((e) => e.controller.text).join(' ');
    final wordCount = rawPlainText.trim().isEmpty
        ? 0
        : rawPlainText.trim().split(RegExp(r'\s+')).length;
    final charCount = _lines.fold<int>(0, (sum, e) => sum + e.controller.text.length);

    return Scaffold(
      backgroundColor: screenBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: _saveNote,
        ),
        title: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: _category,
            borderRadius: BorderRadius.circular(16),
            icon: const Icon(Icons.arrow_drop_down_rounded),
            items: noteCategories
                .where((c) => c != 'Semua')
                .map((cat) => DropdownMenuItem(
                      value: cat,
                      child: Text(
                        cat,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                    ))
                .toList(),
            onChanged: (val) {
              if (val != null) {
                setState(() {
                  _category = val;
                });
              }
            },
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: Icon(
              _isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
              color: _isPinned ? palette.accentColor : null,
            ),
            tooltip: _isPinned ? 'Lepas Sematan' : 'Sematkan',
            onPressed: () {
              setState(() {
                _isPinned = !_isPinned;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.palette_outlined),
            tooltip: 'Pilih Warna',
            onPressed: _showColorPickerModal,
          ),
          IconButton(
            icon: const Icon(Icons.copy_rounded),
            tooltip: 'Salin Catatan',
            onPressed: _copyNoteToClipboard,
          ),
          if (widget.note != null)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded,
                  color: Colors.redAccent),
              tooltip: 'Hapus Catatan',
              onPressed: _confirmDelete,
            ),
          IconButton(
            icon: const Icon(Icons.check_rounded, color: Color(0xFF8B5CF6)),
            tooltip: 'Simpan',
            onPressed: _saveNote,
          ),
        ],
      ),
      body: Column(
        children: [
          // Header info: word count, font indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: Row(
              children: [
                Text(
                  '$wordCount Kata  •  $charCount Karakter',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: palette.accentColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.text_fields_rounded,
                          size: 13, color: palette.accentColor),
                      const SizedBox(width: 4),
                      Text(
                        '$_fontFamily (${_fontSize.toInt()}pt)',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: palette.accentColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, thickness: 0.5),

          // SCROLLABLE UNIFIED BLOCK EDITOR (JUDUL + BARIS TEKS & CEKLIS MENYATU)
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () {
                // Ketuk area kosong di bawah untuk fokus ke baris terakhir
                if (_lines.isNotEmpty) {
                  _lines.last.focusNode.requestFocus();
                }
              },
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 180),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title Field
                    TextField(
                      controller: _titleController,
                      style: getCustomTextStyle(
                        _fontFamily,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                      scrollPhysics: const NeverScrollableScrollPhysics(),
                      decoration: InputDecoration(
                        hintText: 'Judul Catatan...',
                        hintStyle: getCustomTextStyle(
                          _fontFamily,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.withValues(alpha: 0.6),
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Daftar Baris Dinamis (Bisa berupa teks biasa atau baris dengan kotak ceklis estetik)
                    ...List.generate(_lines.length, (index) {
                      final line = _lines[index];
                      return Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: line.isChecklist ? 4.0 : 1.0,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Kotak Ceklis Estetik (muncul hanya jika baris ini diaktifkan ceklisnya)
                            if (line.isChecklist) ...[
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  // Unfocus agar keyboard/kursor teks tidak muncul saat klik centang
                                  FocusScope.of(context).unfocus();
                                  setState(() {
                                    line.isDone = !line.isDone;
                                  });
                                  HapticFeedback.lightImpact();
                                },
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 10),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: line.isDone
                                          ? palette.accentColor
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(7),
                                      border: Border.all(
                                        color: line.isDone
                                            ? palette.accentColor
                                            : (isDark
                                                ? Colors.grey[500]!
                                                : Colors.grey[400]!),
                                        width: 2,
                                      ),
                                    ),
                                    child: line.isDone
                                        ? const Icon(
                                            Icons.check_rounded,
                                            size: 16,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                ),
                              ),
                            ],

                            // Field Tulisan Baris Ini
                            Expanded(
                              child: TextField(
                                controller: line.controller,
                                focusNode: line.focusNode,
                                maxLines: null,
                                keyboardType: TextInputType.multiline,
                                scrollPhysics:
                                    const NeverScrollableScrollPhysics(),
                                onChanged: (val) =>
                                    _handleLineChanged(index, val),
                                style: getCustomTextStyle(
                                  _fontFamily,
                                  fontSize: _fontSize,
                                  height: 1.5,
                                  color: (line.isChecklist && line.isDone)
                                      ? (isDark
                                          ? Colors.grey[500]
                                          : Colors.grey[500])
                                      : null,
                                ).copyWith(
                                  decoration: (line.isChecklist && line.isDone)
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                ),
                                decoration: InputDecoration(
                                  hintText: index == 0
                                      ? 'Tulis catatan di sini...'
                                      : (line.isChecklist
                                          ? 'Tulis item ceklis...'
                                          : null),
                                  hintStyle: getCustomTextStyle(
                                    _fontFamily,
                                    fontSize: _fontSize,
                                    color: Colors.grey.withValues(alpha: 0.5),
                                    height: 1.5,
                                  ),
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding:
                                      const EdgeInsets.symmetric(vertical: 3),
                                ),
                              ),
                            ),

                            // Tombol hapus baris (muncul saat baris ceklis aktif dan lebih dari 1 baris)
                            if (line.isChecklist && _lines.length > 1)
                              IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 28,
                                  minHeight: 28,
                                ),
                                icon: Icon(
                                  Icons.close_rounded,
                                  size: 17,
                                  color: Colors.grey.withValues(alpha: 0.7),
                                ),
                                tooltip: 'Hapus Baris Ceklis',
                                onPressed: () {
                                  setState(() {
                                    final removed = _lines.removeAt(index);
                                    removed.dispose();
                                    if (_activeLineIndex >= _lines.length) {
                                      _activeLineIndex = _lines.length - 1;
                                    }
                                  });
                                },
                              ),
                          ],
                        ),
                      );
                    }),

                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ),
          ),

          // BOTTOM TEXT EDITOR TOOLBAR
          _buildEditorToolbar(isDark, palette),
        ],
      ),
    );
  }

  Widget _buildEditorToolbar(bool isDark, NotePalette palette) {
    final isCurrentLineChecklist = _lines.isNotEmpty &&
        _activeLineIndex >= 0 &&
        _activeLineIndex < _lines.length &&
        _lines[_activeLineIndex].isChecklist;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E212B) : Colors.white,
        border: Border(
          top: BorderSide(
            color: Colors.grey.withValues(alpha: 0.15),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              // 1. Change Font Button
              _toolbarButton(
                icon: Icons.font_download_rounded,
                label: 'Font',
                onPressed: _showFontPickerModal,
                accentColor: palette.accentColor,
              ),

              const SizedBox(width: 6),

              // 2. Insert Symbols & Emojis Button
              _toolbarButton(
                icon: Icons.functions_rounded,
                label: 'Simbol & Emoji',
                onPressed: _showSymbolPickerModal,
                accentColor: const Color(0xFF8B5CF6),
                isHighlighted: true,
              ),

              const SizedBox(width: 6),

              // 3. Toggle Checklist on Current Line Button
              _toolbarButton(
                icon: isCurrentLineChecklist
                    ? Icons.check_box_rounded
                    : Icons.check_box_outlined,
                label: '+ Kotak Ceklis',
                onPressed: _toggleChecklistOnActiveLine,
                accentColor: const Color(0xFF10B981),
                isHighlighted: true,
              ),

              const SizedBox(width: 6),

              // 4. Font Size Controls
              Container(
                height: 38,
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.grey.withValues(alpha: 0.15)
                      : Colors.grey.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 32),
                      icon: const Icon(Icons.remove, size: 16),
                      tooltip: 'Kecilkan Font',
                      onPressed: () {
                        if (_fontSize > 12) {
                          setState(() {
                            _fontSize -= 2;
                          });
                        }
                      },
                    ),
                    Text(
                      '${_fontSize.toInt()}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 32),
                      icon: const Icon(Icons.add, size: 16),
                      tooltip: 'Besarkan Font',
                      onPressed: () {
                        if (_fontSize < 36) {
                          setState(() {
                            _fontSize += 2;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 6),

              // 5. Quick Bullet Point
              _toolbarIconButton(
                icon: Icons.format_list_bulleted_rounded,
                tooltip: 'Tambah Bullet (•)',
                onPressed: () => _insertTextAtCursor('• '),
              ),

              // 6. Quick Star Bookmark
              _toolbarIconButton(
                icon: Icons.star_border_rounded,
                tooltip: 'Tambah Bintang (★)',
                onPressed: () => _insertTextAtCursor('★ '),
              ),

              // 7. Quick Timestamp
              _toolbarIconButton(
                icon: Icons.access_time_rounded,
                tooltip: 'Sisipkan Tanggal & Jam',
                onPressed: () {
                  final now = DateTime.now();
                  _insertTextAtCursor(' [${formatTanggal(now)}] ');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _toolbarButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required Color accentColor,
    bool isHighlighted = false,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isHighlighted
              ? accentColor.withValues(alpha: 0.18)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isHighlighted
                ? accentColor
                : Colors.grey.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon,
                size: 16, color: isHighlighted ? accentColor : null),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isHighlighted ? accentColor : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _toolbarIconButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      icon: Icon(icon, size: 20),
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}