import 'package:flutter/material.dart';
import 'package:marginalia/core/richtext/rich_text_document.dart';

class _RichEditSnapshot {
  const _RichEditSnapshot({
    required this.document,
    required this.selection,
    required this.typingStyle,
  });

  final RichTextDocument document;
  final TextSelection selection;
  final RichTextStyleFlags typingStyle;
}

/// Shared WYSIWYG [TextEditingController] powering both Aurelia's Note Editor
/// and Wallpaper Studio rich-text editor.
///
/// Features:
/// - Live rendered Bold, Italic, and overlapping Bold+Italic inside [TextField].
/// - Character-range mixed formatting without raw markdown tokens.
/// - Active typing-style continuation when cursor is collapsed.
/// - Accurate toolbar state (`off`, `on`, `mixed`) synced on every cursor/selection move.
/// - Built-in atomic Undo / Redo for both formatting toggles and text edits.
class RichTextEditingController extends TextEditingController {
  RichTextEditingController({
    RichTextDocument? initialDocument,
  })  : _document = initialDocument ?? RichTextDocument.empty,
        super(text: initialDocument?.plainText ?? '');

  static const int _maxHistory = 80;

  RichTextDocument _document;
  RichTextStyleFlags _typingStyle = RichTextStyleFlags.none;
  TextSelection _lastSyncedSelection = const TextSelection.collapsed(offset: 0);
  bool _internalUpdate = false;

  final List<_RichEditSnapshot> _undoStack = [];
  final List<_RichEditSnapshot> _redoStack = [];

  RichTextDocument get document => _document;
  RichTextStyleFlags get typingStyle => _typingStyle;

  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;

  FormatToggleState get boldState => _document.boldStateForSelection(
        selection,
        typingBold: _typingStyle.bold,
      );

  FormatToggleState get italicState => _document.italicStateForSelection(
        selection,
        typingItalic: _typingStyle.italic,
      );

  /// Loads a [RichTextDocument] (clears undo history).
  void loadDocument(RichTextDocument doc, {int? cursorOffset}) {
    _undoStack.clear();
    _redoStack.clear();
    _document = doc;
    final offset = (cursorOffset ?? doc.plainText.length)
        .clamp(0, doc.plainText.length);
    _typingStyle = doc.styleForCollapsedCursor(offset);
    _internalUpdate = true;
    try {
      final nextSelection = TextSelection.collapsed(offset: offset);
      _lastSyncedSelection = nextSelection;
      super.value = TextEditingValue(
        text: doc.plainText,
        selection: nextSelection,
      );
    } finally {
      _internalUpdate = false;
    }
  }

  /// Loads existing plain text or inline markup (`**bold**`, `*italic*`,
  /// `***bold italic***`) into the controller.
  void loadFromMarkup(String raw, {int? cursorOffset}) {
    loadDocument(
      RichTextDocument.fromMarkup(raw),
      cursorOffset: cursorOffset,
    );
  }

  String toStorageMarkup() => _document.toMarkup();

  @override
  set value(TextEditingValue newValue) {
    if (_internalUpdate) {
      super.value = newValue;
      return;
    }

    final textChanged = newValue.text != _document.plainText;
    if (textChanged) {
      _pushUndoSnapshot();
      _document = _document.applyTextEdit(
        newValue.text,
        typingStyle: _typingStyle,
      );
      _lastSyncedSelection = newValue.selection;
    } else if (newValue.selection != _lastSyncedSelection) {
      final prevSel = _lastSyncedSelection;
      _lastSyncedSelection = newValue.selection;
      final movedToNewOffset = prevSel.isValid &&
          newValue.selection.isValid &&
          newValue.selection.isCollapsed &&
          (!prevSel.isCollapsed ||
              prevSel.baseOffset != newValue.selection.baseOffset);
      if (movedToNewOffset) {
        _typingStyle = _document.styleForCollapsedCursor(
          newValue.selection.baseOffset,
        );
      }
    }

    super.value = newValue;
  }

  /// Toggles Bold for the current selection (or toggles active typing Bold
  /// when no text is selected). Never disturbs Italic or other styles.
  void toggleBold() {
    final sel = selection;
    if (!sel.isValid || sel.isCollapsed) {
      _pushUndoSnapshot();
      _typingStyle = _typingStyle.copyWith(bold: !_typingStyle.bold);
      notifyListeners();
      return;
    }

    _pushUndoSnapshot();
    final updated = _document.toggleBold(sel.start, sel.end);
    _document = updated;
    final nextState = updated.boldStateForSelection(sel, typingBold: false);
    _typingStyle = _typingStyle.copyWith(bold: nextState == FormatToggleState.on);
    notifyListeners();
  }

  /// Toggles Italic for the current selection (or toggles active typing Italic
  /// when no text is selected). Never disturbs Bold or other styles.
  void toggleItalic() {
    final sel = selection;
    if (!sel.isValid || sel.isCollapsed) {
      _pushUndoSnapshot();
      _typingStyle = _typingStyle.copyWith(italic: !_typingStyle.italic);
      notifyListeners();
      return;
    }

    _pushUndoSnapshot();
    final updated = _document.toggleItalic(sel.start, sel.end);
    _document = updated;
    final nextState = updated.italicStateForSelection(sel, typingItalic: false);
    _typingStyle =
        _typingStyle.copyWith(italic: nextState == FormatToggleState.on);
    notifyListeners();
  }

  /// Inserts a block prefix (e.g. `\n## `, `\n> `, `\n- `) while preserving
  /// all existing rich-text spans cleanly.
  void insertBlockPrefix(String prefix) {
    final sel = selection;
    final start = sel.isValid ? sel.start : text.length;
    final end = sel.isValid ? sel.end : text.length;
    final updatedText = text.replaceRange(start, end, prefix);
    final nextCursor = start + prefix.length;
    value = TextEditingValue(
      text: updatedText,
      selection: TextSelection.collapsed(offset: nextCursor),
    );
  }

  void undo() {
    if (!canUndo) return;
    _redoStack.add(
      _RichEditSnapshot(
        document: _document,
        selection: selection,
        typingStyle: _typingStyle,
      ),
    );
    final prev = _undoStack.removeLast();
    _restoreSnapshot(prev);
  }

  void redo() {
    if (!canRedo) return;
    _undoStack.add(
      _RichEditSnapshot(
        document: _document,
        selection: selection,
        typingStyle: _typingStyle,
      ),
    );
    final next = _redoStack.removeLast();
    _restoreSnapshot(next);
  }

  void _pushUndoSnapshot() {
    _undoStack.add(
      _RichEditSnapshot(
        document: _document,
        selection: selection,
        typingStyle: _typingStyle,
      ),
    );
    if (_undoStack.length > _maxHistory) {
      _undoStack.removeAt(0);
    }
    _redoStack.clear();
  }

  void _restoreSnapshot(_RichEditSnapshot snap) {
    _document = snap.document;
    _typingStyle = snap.typingStyle;
    final clampedBase =
        snap.selection.baseOffset.clamp(0, _document.plainText.length);
    final clampedExtent =
        snap.selection.extentOffset.clamp(0, _document.plainText.length);
    final restoredSel = TextSelection(
      baseOffset: clampedBase,
      extentOffset: clampedExtent,
    );
    _internalUpdate = true;
    try {
      _lastSyncedSelection = restoredSel;
      super.value = TextEditingValue(
        text: _document.plainText,
        selection: restoredSel,
      );
    } finally {
      _internalUpdate = false;
    }
    notifyListeners();
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final base = style ?? DefaultTextStyle.of(context).style;
    return _document.buildTextSpan(baseStyle: base);
  }
}
