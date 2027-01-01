import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:marginalia/features/journal/data/journal_repository.dart';

enum AutosaveStatus {
  idle,
  saving,
  saved,
  recoveringDraft,
  error,
}

/// Manages debounced automatic saving (600ms) and crash-safe draft recovery
/// for a note editor session.
///
/// Guarantees:
/// - Never reports [AutosaveStatus.saved] before the SQLite transaction succeeds.
/// - Writes a lightweight recovery draft immediately on edit.
/// - Flushes pending changes on navigation away or disposal.
class AutosaveController extends ChangeNotifier {
  AutosaveController({
    required this.noteId,
    required JournalRepository repository,
    this.debounceDuration = const Duration(milliseconds: 600),
  }) : _repository = repository;

  final String noteId;
  final JournalRepository _repository;
  final Duration debounceDuration;

  AutosaveStatus _status = AutosaveStatus.idle;
  AutosaveStatus get status => _status;

  Timer? _debounceTimer;
  String _lastCommittedTitle = '';
  String _lastCommittedContent = '';
  String _pendingTitle = '';
  String _pendingContent = '';
  int _pendingCursor = 0;
  double _pendingScroll = 0.0;
  bool _hasPendingChanges = false;
  bool _isDisposed = false;

  String get statusLabel {
    switch (_status) {
      case AutosaveStatus.saving:
        return 'Saving...';
      case AutosaveStatus.saved:
        return 'Saved';
      case AutosaveStatus.recoveringDraft:
        return 'Recovering draft...';
      case AutosaveStatus.error:
        return 'Save pending';
      case AutosaveStatus.idle:
        return '';
    }
  }

  /// Initializes baseline state and checks for any unrecovered crash draft.
  /// Returns a recovered draft if one is newer than the persisted note.
  Future<({String title, String content, int cursor, double scroll, bool recovered})>
      initialize({
    required String persistedTitle,
    required String persistedContent,
    required int persistedCursor,
    required double persistedScroll,
    required DateTime persistedUpdatedAt,
  }) async {
    _lastCommittedTitle = persistedTitle;
    _lastCommittedContent = persistedContent;
    _pendingTitle = persistedTitle;
    _pendingContent = persistedContent;
    _pendingCursor = persistedCursor;
    _pendingScroll = persistedScroll;

    final draft = await _repository.getDraftRecovery(noteId);
    if (draft != null &&
        !draft.updatedAt.isBefore(persistedUpdatedAt) &&
        (draft.title != persistedTitle || draft.content != persistedContent)) {
      _setStatus(AutosaveStatus.recoveringDraft);
      _pendingTitle = draft.title;
      _pendingContent = draft.content;
      _pendingCursor = draft.cursorOffset;
      _pendingScroll = draft.scrollOffset;
      _hasPendingChanges = true;
      await flushNow();
      return (
        title: draft.title,
        content: draft.content,
        cursor: draft.cursorOffset,
        scroll: draft.scrollOffset,
        recovered: true,
      );
    }

    return (
      title: persistedTitle,
      content: persistedContent,
      cursor: persistedCursor,
      scroll: persistedScroll,
      recovered: false,
    );
  }

  /// Called whenever the user edits title, content, formatting, cursor, or scroll.
  void onChanged({
    required String title,
    required String content,
    required int cursorOffset,
    required double scrollOffset,
  }) {
    _pendingTitle = title;
    _pendingContent = content;
    _pendingCursor = cursorOffset;
    _pendingScroll = scrollOffset;

    final contentChanged =
        title != _lastCommittedTitle || content != _lastCommittedContent;
    if (!contentChanged) return;

    _hasPendingChanges = true;
    _setStatus(AutosaveStatus.saving);

    // Immediate crash-recovery write
    unawaited(
      _repository.writeDraftRecovery(
        noteId: noteId,
        title: title,
        content: content,
        cursorOffset: cursorOffset,
        scrollOffset: scrollOffset,
      ),
    );

    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounceDuration, () {
      unawaited(flushNow());
    });
  }

  /// Commits any pending changes immediately inside a SQLite transaction.
  Future<void> flushNow() async {
    _debounceTimer?.cancel();
    if (!_hasPendingChanges) return;

    final titleToSave = _pendingTitle;
    final contentToSave = _pendingContent;
    final cursorToSave = _pendingCursor;
    final scrollToSave = _pendingScroll;

    _setStatus(AutosaveStatus.saving);
    try {
      await _repository.saveNoteTransactional(
        noteId: noteId,
        title: titleToSave,
        content: contentToSave,
        cursorOffset: cursorToSave,
        scrollOffset: scrollToSave,
      );
      _lastCommittedTitle = titleToSave;
      _lastCommittedContent = contentToSave;
      if (_pendingTitle == titleToSave && _pendingContent == contentToSave) {
        _hasPendingChanges = false;
      }
      _setStatus(AutosaveStatus.saved);
    } catch (_) {
      _setStatus(AutosaveStatus.error);
    }
  }

  void _setStatus(AutosaveStatus next) {
    if (_isDisposed || _status == next) return;
    _status = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _debounceTimer?.cancel();
    if (_hasPendingChanges) {
      unawaited(
        _repository.saveNoteTransactional(
          noteId: noteId,
          title: _pendingTitle,
          content: _pendingContent,
          cursorOffset: _pendingCursor,
          scrollOffset: _pendingScroll,
        ),
      );
    }
    super.dispose();
  }
}
