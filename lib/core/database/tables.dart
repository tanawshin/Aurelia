import 'package:drift/drift.dart';

/// Core notes and memory fragments table.
class Notes extends Table {
  TextColumn get id => text()();
  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get content => text().withDefault(const Constant(''))();
  BoolColumn get isFragment => boolean().withDefault(const Constant(false))();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  TextColumn get coverImagePath => text().nullable()();
  TextColumn get notebookId => text().nullable().references(Notebooks, #id, onDelete: KeyAction.setNull)();
  IntColumn get cursorOffset => integer().withDefault(const Constant(0))();
  RealColumn get scrollOffset => real().withDefault(const Constant(0.0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get lastOpenedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Revision history checkpoints for notes.
class NoteVersions extends Table {
  TextColumn get id => text()();
  TextColumn get noteId => text().references(Notes, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  TextColumn get content => text()();
  TextColumn get summary => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Marginal annotations attached to a note, optionally convertible to standalone notes.
class Annotations extends Table {
  TextColumn get id => text()();
  TextColumn get noteId => text().references(Notes, #id, onDelete: KeyAction.cascade)();
  TextColumn get quoteText => text().withDefault(const Constant(''))();
  TextColumn get commentText => text()();
  IntColumn get startOffset => integer().withDefault(const Constant(0))();
  IntColumn get endOffset => integer().withDefault(const Constant(0))();
  TextColumn get convertedNoteId => text().nullable().references(Notes, #id, onDelete: KeyAction.setNull)();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Bidirectional/directed connections between notes.
/// Suggested connections are kept separate from confirmed connections via [isSuggested].
class NoteLinks extends Table {
  TextColumn get id => text()();
  TextColumn get sourceNoteId => text().references(Notes, #id, onDelete: KeyAction.cascade)();
  TextColumn get targetNoteId => text().references(Notes, #id, onDelete: KeyAction.cascade)();
  TextColumn get label => text().withDefault(const Constant(''))();
  BoolColumn get isSuggested => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Digital notebooks for organising scanned pages and notes.
class Notebooks extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get coverImagePath => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Scanned notebook pages. Original image is ALWAYS preserved.
class ScannedPages extends Table {
  TextColumn get id => text()();
  TextColumn get notebookId => text().nullable().references(Notebooks, #id, onDelete: KeyAction.setNull)();
  TextColumn get originalImagePath => text()();
  TextColumn get processedImagePath => text().nullable()();
  TextColumn get thumbnailPath => text().nullable()();
  TextColumn get extractedText => text().withDefault(const Constant(''))();
  TextColumn get linkedNoteId => text().nullable().references(Notes, #id, onDelete: KeyAction.setNull)();
  IntColumn get pageNumber => integer().withDefault(const Constant(1))();
  TextColumn get languageCode => text().withDefault(const Constant('en'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Segmented content blocks extracted from a scanned page.
class TextBlocks extends Table {
  TextColumn get id => text()();
  TextColumn get scannedPageId => text().references(ScannedPages, #id, onDelete: KeyAction.cascade)();
  /// heading | paragraph | list | drawing | marginal_annotation | handwritten | printed
  TextColumn get blockType => text().withDefault(const Constant('paragraph'))();
  TextColumn get content => text().withDefault(const Constant(''))();
  RealColumn get x => real().withDefault(const Constant(0.0))();
  RealColumn get y => real().withDefault(const Constant(0.0))();
  RealColumn get width => real().withDefault(const Constant(1.0))();
  RealColumn get height => real().withDefault(const Constant(0.1))();
  RealColumn get confidence => real().withDefault(const Constant(0.0))();
  TextColumn get convertedNoteId => text().nullable().references(Notes, #id, onDelete: KeyAction.setNull)();
  IntColumn get orderIndex => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Local file attachments (images, PDFs, documents) linked to notes.
class Attachments extends Table {
  TextColumn get id => text()();
  TextColumn get noteId => text().references(Notes, #id, onDelete: KeyAction.cascade)();
  TextColumn get filePath => text()();
  TextColumn get originalName => text()();
  TextColumn get mimeType => text().withDefault(const Constant('image/jpeg'))();
  IntColumn get sizeBytes => integer().withDefault(const Constant(0))();
  TextColumn get caption => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Time capsules & scheduled memory resurfacing (Echoes).
class EchoSchedule extends Table {
  TextColumn get id => text()();
  TextColumn get noteId => text().references(Notes, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get triggerAt => dateTime()();
  TextColumn get label => text().withDefault(const Constant('Time Capsule'))();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  IntColumn get notificationId => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Crash-safe draft recovery table.
class DraftRecovery extends Table {
  TextColumn get noteId => text()();
  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get content => text().withDefault(const Constant(''))();
  IntColumn get cursorOffset => integer().withDefault(const Constant(0))();
  RealColumn get scrollOffset => real().withDefault(const Constant(0.0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {noteId};
}

/// Persisted custom and built-in themes.
class CustomThemes extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  BoolColumn get isBuiltIn => boolean().withDefault(const Constant(false))();
  BoolColumn get isDark => boolean().withDefault(const Constant(false))();
  IntColumn get primaryBg => integer()();
  IntColumn get secondaryBg => integer()();
  IntColumn get cardBg => integer()();
  IntColumn get primaryAccent => integer()();
  IntColumn get secondaryAccent => integer()();
  IntColumn get mutedPink => integer()();
  IntColumn get warmBrown => integer()();
  IntColumn get primaryText => integer()();
  IntColumn get secondaryText => integer()();
  IntColumn get borderColor => integer()();
  IntColumn get highlightColor => integer()();
  TextColumn get fontFamilyHeading => text().withDefault(const Constant('serif'))();
  TextColumn get fontFamilyBody => text().withDefault(const Constant('sans-serif'))();
  TextColumn get backgroundImagePath => text().nullable()();
  RealColumn get backgroundOpacity => real().withDefault(const Constant(0.15))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Key-value local user preferences.
class UserPreferences extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// Per-note custom background image, display mode, visual filters, and text readability settings.
class NoteAppearances extends Table {
  TextColumn get noteId => text().references(Notes, #id, onDelete: KeyAction.cascade)();
  TextColumn get backgroundImagePath => text().nullable()();
  /// cover | contain | stretch | original
  TextColumn get displayMode => text().withDefault(const Constant('cover'))();
  /// full_note | journal_page
  TextColumn get placementMode => text().withDefault(const Constant('full_note'))();
  RealColumn get opacity => real().withDefault(const Constant(0.35))();
  RealColumn get brightness => real().withDefault(const Constant(0.0))();
  RealColumn get blur => real().withDefault(const Constant(0.0))();
  RealColumn get saturation => real().withDefault(const Constant(1.0))();
  RealColumn get scale => real().withDefault(const Constant(1.0))();
  RealColumn get offsetX => real().withDefault(const Constant(0.0))();
  RealColumn get offsetY => real().withDefault(const Constant(0.0))();
  TextColumn get alignment => text().withDefault(const Constant('center'))();
  IntColumn get overlayColor => integer().nullable()();
  RealColumn get overlayOpacity => real().withDefault(const Constant(0.0))();
  IntColumn get textColor => integer().nullable()();
  RealColumn get textSurfaceOpacity => real().withDefault(const Constant(0.0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {noteId};
}

/// Per-note independent typography settings (title font, body font, size, weight, spacing).
class NoteTypographies extends Table {
  TextColumn get noteId => text().references(Notes, #id, onDelete: KeyAction.cascade)();
  TextColumn get titleFontId => text().withDefault(const Constant('libre_baskerville'))();
  TextColumn get bodyFontId => text().withDefault(const Constant('inter'))();
  RealColumn get fontSize => real().withDefault(const Constant(16.0))();
  IntColumn get fontWeight => integer().withDefault(const Constant(400))();
  RealColumn get lineSpacing => real().withDefault(const Constant(1.6))();
  RealColumn get letterSpacing => real().withDefault(const Constant(0.0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {noteId};
}

/// Saved local wallpaper presets created in the Aurelia Wallpaper Editor.
class WallpaperPresets extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get layoutType => text().withDefault(const Constant('cottagecore'))();
  TextColumn get configJson => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Editable wallpaper studio projects stored locally with full layer state.
class WallpaperProjects extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get sourceNoteId => text().nullable().references(Notes, #id, onDelete: KeyAction.setNull)();
  TextColumn get aspectPreset => text().withDefault(const Constant('9:19.5'))();
  TextColumn get compositionJson => text()();
  TextColumn get thumbnailPath => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
