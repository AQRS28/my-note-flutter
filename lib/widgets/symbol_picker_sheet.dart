import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ---------------------------------------------------------------------------
// SYMBOL & EMOJI PICKER SHEET (CATEGORIZED SYMBOLS)
// ---------------------------------------------------------------------------
class SymbolPickerSheet extends StatefulWidget {
  final Function(String symbol) onSymbolSelected;

  const SymbolPickerSheet({super.key, required this.onSymbolSelected});

  @override
  State<SymbolPickerSheet> createState() => _SymbolPickerSheetState();
}

class _SymbolPickerSheetState extends State<SymbolPickerSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final Map<String, List<String>> _symbolCategories = {
    'Matematika': [
      '±', '×', '÷', '=', '≠', '≈', '≤', '≥', '∞', '√', 'π', '∑',
      '°', '℃', '℉', '‰', '%', '∆', 'Ω', '²', '³', '½', '¼', '¾',
      'µ', 'α', 'β', 'γ', 'θ', 'λ', '∂', '∫', '¬', '∧', '∨', '⊕'
    ],
    'Panah': [
      '→', '←', '↑', '↓', '⇄', '⇅', '➔', '➜', '➤', '↳', '↵', '⇒',
      '⇐', '⇔', '⇑', '⇓', '⇢', '⇠', '▶', '◀', '▲', '▼', '►', '◄',
      '↪', '↩', '↷', '↶', '⇌', '⇋', '↗', '↘', '↙', '↖'
    ],
    'Penanda': [
      '•', '◦', '▪', '▫', '★', '☆', '✦', '✧', '◆', '◇', '✓', '✔',
      '✗', '✘', '✕', '☑', '☐', '☒', '❍', '✓', '❖', '✿', '❀', '❁',
      '❂', '❄', '✪', '✫', '✬', '✭', '✮', '✯'
    ],
    'Tipografi': [
      '“', '”', '‘', '’', '«', '»', '—', '–', '…', '©', '®', '™',
      '§', '¶', '•', '·', '¿', '¡', '†', '‡', '‰', '‹', '›', '‹',
      '~', '^', '|', '\\', '/', '@', '#', '&'
    ],
    'Mata Uang': [
      'Rp', '\$', '€', '£', '¥', '₩', '¢', '฿', '₹', '₽', '₫', '₱',
      '₺', '₴', '₸', '₪', '﷼', 'CHF', '元', '円'
    ],
    'Emoji': [
      '📝', '📌', '💡', '⭐', '🔥', '❤️', '✅', '⚠️', '📅', '🎯',
      '🏷️', '🚀', '💬', '🔍', '🎨', '✨', '🎉', '☕', '📚', '💻',
      '📱', '⏰', '🔔', '📢', '🔑', '🔒', '💼', '🎁', '🏆', '💯',
      '👍', '👏', '🙌', '🤝', '😊', '🤔', '😎', '🥳', '✨', '🌟'
    ],
  };

  @override
  void initState() {
    super.initState();
    _tabController =
        TabController(length: _symbolCategories.keys.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final keys = _symbolCategories.keys.toList();

    return Container(
      height: 420,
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
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
            child: Row(
              children: [
                const Icon(Icons.category_rounded,
                    color: Color(0xFF8B5CF6), size: 22),
                const SizedBox(width: 8),
                const Text(
                  'Koleksi Simbol & Emoji',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Text(
                  'Sentuh untuk memasukkan',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),

          // Categories Tab Bar
          TabBar(
            controller: _tabController,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelColor: const Color(0xFF8B5CF6),
            unselectedLabelColor: isDark ? Colors.grey[400] : Colors.grey[600],
            indicatorColor: const Color(0xFF8B5CF6),
            indicatorWeight: 3,
            tabs: keys.map((key) => Tab(text: key)).toList(),
          ),

          const Divider(height: 1),

          // Grid View of Symbols
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: keys.map((key) {
                final symbols = _symbolCategories[key]!;
                return GridView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 6,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.1,
                  ),
                  itemCount: symbols.length,
                  itemBuilder: (context, index) {
                    final item = symbols[index];
                    return InkWell(
                      onTap: () {
                        widget.onSymbolSelected(item);
                        HapticFeedback.lightImpact();
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.06)
                              : Colors.grey.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.grey.withValues(alpha: 0.12),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            item,
                            style: TextStyle(
                              fontSize: key == 'Emoji' ? 22 : 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
