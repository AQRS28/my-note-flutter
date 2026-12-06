import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// DATA MODEL: CHECKLIST ITEM
// ---------------------------------------------------------------------------
class ChecklistItem {
  final String id;
  String text;
  bool isDone;

  ChecklistItem({
    required this.id,
    required this.text,
    this.isDone = false,
  });

  ChecklistItem copyWith({
    String? id,
    String? text,
    bool? isDone,
  }) {
    return ChecklistItem(
      id: id ?? this.id,
      text: text ?? this.text,
      isDone: isDone ?? this.isDone,
    );
  }
}

// ---------------------------------------------------------------------------
// DATA MODEL: NOTE
// ---------------------------------------------------------------------------
class Note {
  final String id;
  String title;
  String content;
  List<ChecklistItem> checklist;
  String fontFamily;
  double fontSize;
  int colorIndex;
  String category;
  bool isPinned;
  DateTime updatedAt;

  Note({
    required this.id,
    required this.title,
    required this.content,
    List<ChecklistItem>? checklist,
    this.fontFamily = 'Poppins',
    this.fontSize = 16.0,
    this.colorIndex = 0,
    this.category = 'Pribadi',
    this.isPinned = false,
    DateTime? updatedAt,
  })  : checklist = checklist ?? [],
        updatedAt = updatedAt ?? DateTime.now();

  Note copyWith({
    String? id,
    String? title,
    String? content,
    List<ChecklistItem>? checklist,
    String? fontFamily,
    double? fontSize,
    int? colorIndex,
    String? category,
    bool? isPinned,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      checklist:
          checklist ?? this.checklist.map((e) => e.copyWith()).toList(),
      fontFamily: fontFamily ?? this.fontFamily,
      fontSize: fontSize ?? this.fontSize,
      colorIndex: colorIndex ?? this.colorIndex,
      category: category ?? this.category,
      isPinned: isPinned ?? this.isPinned,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

// ---------------------------------------------------------------------------
// THEME & COLOR PALETTES
// ---------------------------------------------------------------------------
class NotePalette {
  final String name;
  final Color lightColor;
  final Color darkColor;
  final Color accentColor;

  const NotePalette({
    required this.name,
    required this.lightColor,
    required this.darkColor,
    required this.accentColor,
  });
}

final List<NotePalette> notePalettes = [
  const NotePalette(
    name: 'Ungu Lavender',
    lightColor: Color(0xFFF1EBFD),
    darkColor: Color(0xFF2B2240),
    accentColor: Color(0xFF8B5CF6),
  ),
  const NotePalette(
    name: 'Hijau Mint',
    lightColor: Color(0xFFE8F7EE),
    darkColor: Color(0xFF1B3828),
    accentColor: Color(0xFF10B981),
  ),
  const NotePalette(
    name: 'Koral Peach',
    lightColor: Color(0xFFFFECE5),
    darkColor: Color(0xFF3F2620),
    accentColor: Color(0xFFF97316),
  ),
  const NotePalette(
    name: 'Biru Langit',
    lightColor: Color(0xFFE6F3FE),
    darkColor: Color(0xFF1E2E44),
    accentColor: Color(0xFF0EA5E9),
  ),
  const NotePalette(
    name: 'Kuning Madu',
    lightColor: Color(0xFFFEF8DB),
    darkColor: Color(0xFF3E371C),
    accentColor: Color(0xFFF59E0B),
  ),
  const NotePalette(
    name: 'Merah Muda Rose',
    lightColor: Color(0xFFFCE7F0),
    darkColor: Color(0xFF402030),
    accentColor: Color(0xFFEC4899),
  ),
  const NotePalette(
    name: 'Abu Elegan',
    lightColor: Color(0xFFF3F4F6),
    darkColor: Color(0xFF252830),
    accentColor: Color(0xFF6B7280),
  ),
];

final List<String> noteCategories = [
  'Semua',
  'Pribadi',
  'Ide',
  'Belajar',
  'Kerja',
  'Belanja',
];

enum NoteAction { saved, deleted }
