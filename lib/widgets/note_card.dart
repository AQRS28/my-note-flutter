import 'package:flutter/material.dart';

import '../models/note_model.dart';
import '../utils/note_helpers.dart';

class NoteCard extends StatelessWidget {
  final Note note;
  final bool isDark;
  final bool isWide;
  final VoidCallback onTap;
  final VoidCallback onTogglePin;
  final ValueChanged<ChecklistItem> onToggleChecklistItem;
  final ValueChanged<int>? onToggleContentLine;

  const NoteCard({
    super.key,
    required this.note,
    required this.isDark,
    this.isWide = false,
    required this.onTap,
    required this.onTogglePin,
    required this.onToggleChecklistItem,
    this.onToggleContentLine,
  });

  @override
  Widget build(BuildContext context) {
    final palette = notePalettes[note.colorIndex % notePalettes.length];
    final cardBg = isDark ? palette.darkColor : palette.lightColor;

    final rawLines =
        note.content.isEmpty ? <String>[] : note.content.split('\n');

    int totalChecklist = 0;
    int doneChecklist = 0;
    for (final line in rawLines) {
      if (line.startsWith('☐ ')) {
        totalChecklist++;
      } else if (line.startsWith('☑ ')) {
        totalChecklist++;
        doneChecklist++;
      }
    }

    // Batas baris aman agar tidak pernah overflow ke bawah
    final maxPreviewLines = isWide ? 3 : 4;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color:
                  palette.accentColor.withValues(alpha: isDark ? 0.35 : 0.25),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: palette.accentColor.withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header card: Category badge & Pin toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                      color: palette.accentColor.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      note.category,
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: palette.accentColor,
                      ),
                    ),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: Icon(
                      note.isPinned
                          ? Icons.push_pin_rounded
                          : Icons.push_pin_outlined,
                      size: 18,
                      color: note.isPinned
                          ? palette.accentColor
                          : (isDark ? Colors.grey[400] : Colors.grey[600]),
                    ),
                    onPressed: onTogglePin,
                    tooltip: note.isPinned ? 'Lepas Sematan' : 'Sematkan',
                  ),
                ],
              ),

              const SizedBox(height: 6),

              // Title
              Text(
                note.title.isNotEmpty ? note.title : 'Tanpa Judul',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: getCustomTextStyle(
                  note.fontFamily,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),

              const SizedBox(height: 6),

              // Unified Content & Aesthetic Checklist Preview
              Expanded(
                child: rawLines.isEmpty
                    ? Text(
                        'Catatan kosong...',
                        style: getCustomTextStyle(
                          note.fontFamily,
                          fontSize: 12.5,
                          color: isDark ? Colors.grey[500] : Colors.grey[500],
                        ),
                      )
                    : ClipRect(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: List.generate(
                            rawLines.length > maxPreviewLines
                                ? maxPreviewLines
                                : rawLines.length,
                            (index) {
                              final line = rawLines[index];
                              final isUnchecked = line.startsWith('☐ ');
                              final isChecked = line.startsWith('☑ ');

                              if (isUnchecked || isChecked) {
                                final itemText = line.substring(2);
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: onToggleContentLine != null
                                        ? () => onToggleContentLine!(index)
                                        : null,
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Container(
                                          width: 15,
                                          height: 15,
                                          decoration: BoxDecoration(
                                            color: isChecked
                                                ? palette.accentColor
                                                : Colors.transparent,
                                            borderRadius:
                                                BorderRadius.circular(4.5),
                                            border: Border.all(
                                              color: isChecked
                                                  ? palette.accentColor
                                                  : (isDark
                                                      ? Colors.grey[400]!
                                                      : Colors.grey[500]!),
                                              width: 1.5,
                                            ),
                                          ),
                                          child: isChecked
                                              ? const Icon(
                                                  Icons.check_rounded,
                                                  size: 11,
                                                  color: Colors.white,
                                                )
                                              : null,
                                        ),
                                        const SizedBox(width: 7),
                                        Expanded(
                                          child: Text(
                                            itemText.isNotEmpty
                                                ? itemText
                                                : 'Item ceklis...',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: getCustomTextStyle(
                                              note.fontFamily,
                                              fontSize: 12.5,
                                              color: isChecked
                                                  ? (isDark
                                                      ? Colors.grey[500]
                                                      : Colors.grey[500])
                                                  : (isDark
                                                      ? Colors.grey[300]
                                                      : Colors.grey[800]),
                                            ).copyWith(
                                              decoration: isChecked
                                                  ? TextDecoration.lineThrough
                                                  : TextDecoration.none,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }

                              if (line.trim().isEmpty) {
                                return const SizedBox(height: 4);
                              }

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 3),
                                child: Text(
                                  line,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: getCustomTextStyle(
                                    note.fontFamily,
                                    fontSize: 12.5,
                                    color: isDark
                                        ? Colors.grey[300]
                                        : Colors.grey[800],
                                    height: 1.3,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
              ),

              const SizedBox(height: 4),

              // Footer: Checklist Progress / Font label & Date
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: totalChecklist > 0
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2.5),
                            decoration: BoxDecoration(
                              color:
                                  palette.accentColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '$doneChecklist/$totalChecklist Selesai',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                color: palette.accentColor,
                              ),
                            ),
                          )
                        : Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2.5),
                            decoration: BoxDecoration(
                              color: Colors.black
                                  .withValues(alpha: isDark ? 0.3 : 0.05),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              note.fontFamily,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    formatTanggal(note.updatedAt, compact: true),
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 10,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}