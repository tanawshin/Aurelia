import 'package:flutter/material.dart';
import 'package:marginalia/core/fonts/aurelia_fonts.dart';
import 'package:marginalia/core/theme/marginalia_theme.dart';

/// Searchable, categorized font library modal with live previews.
Future<AureliaFontSpec?> showAureliaFontPicker({
  required BuildContext context,
  required MarginaliaThemeData theme,
  required String currentFontId,
  String title = 'Choose Font',
}) {
  return showModalBottomSheet<AureliaFontSpec>(
    context: context,
    isScrollControlled: true,
    backgroundColor: theme.primaryBg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => DraggableScrollableSheet(
      initialChildSize: 0.78,
      maxChildSize: 0.94,
      minChildSize: 0.5,
      expand: false,
      builder: (_, scrollController) => _FontPickerBody(
        theme: theme,
        currentFontId: currentFontId,
        title: title,
        scrollController: scrollController,
      ),
    ),
  );
}

class _FontPickerBody extends StatefulWidget {
  const _FontPickerBody({
    required this.theme,
    required this.currentFontId,
    required this.title,
    required this.scrollController,
  });

  final MarginaliaThemeData theme;
  final String currentFontId;
  final String title;
  final ScrollController scrollController;

  @override
  State<_FontPickerBody> createState() => _FontPickerBodyState();
}

class _FontPickerBodyState extends State<_FontPickerBody> {
  String _query = '';
  AureliaFontCategory? _category;

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final filtered = AureliaFonts.all.where((f) {
      if (_category != null && f.category != _category) return false;
      if (_query.trim().isNotEmpty) {
        final q = _query.trim().toLowerCase();
        return f.displayName.toLowerCase().contains(q) ||
            f.description.toLowerCase().contains(q) ||
            f.category.label.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(widget.title,
                    style: Theme.of(context).textTheme.headlineSmall),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search_rounded, size: 20),
              hintText: 'Search fonts by name…',
              isDense: true,
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 38,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: const Text('All'),
                  selected: _category == null,
                  onSelected: (_) => setState(() => _category = null),
                ),
              ),
              ...AureliaFontCategory.values.map(
                (cat) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat.label),
                    selected: _category == cat,
                    onSelected: (_) => setState(() => _category = cat),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.separated(
            controller: widget.scrollController,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            itemCount: filtered.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final font = filtered[i];
              final selected = font.id == widget.currentFontId;
              final sample = font.isDisplayCaps
                  ? 'AURELIA — STRANGE ECHOES'
                  : 'A little world of your own thoughts.';

              return InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => Navigator.pop(context, font),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: selected ? theme.highlightColor : theme.cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected ? theme.primaryAccent : theme.borderColor,
                      width: selected ? 1.6 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              font.displayName,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: theme.secondaryBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${font.category.label} • ${font.license}',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        sample,
                        style: font.apply(
                          fontSize: 18,
                          color: theme.primaryText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        font.description,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
