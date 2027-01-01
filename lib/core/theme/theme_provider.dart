import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marginalia/core/database/app_database.dart';
import 'package:marginalia/core/providers.dart';
import 'package:marginalia/core/theme/marginalia_theme.dart';
import 'package:uuid/uuid.dart';

const _activeThemeKey = 'active_theme_id';

class ThemeState {
  const ThemeState({
    required this.activeTheme,
    required this.allThemes,
  });

  final MarginaliaThemeData activeTheme;
  final List<MarginaliaThemeData> allThemes;
}

class ThemeNotifier extends StateNotifier<ThemeState> {
  ThemeNotifier(this._db)
      : super(
          const ThemeState(
            activeTheme: MarginaliaThemeData.cottagecore,
            allThemes: MarginaliaThemeData.builtInThemes,
          ),
        ) {
    _load();
  }

  final AppDatabase _db;
  static const _uuid = Uuid();

  Future<void> _load() async {
    final rows = await _db.select(_db.customThemes).get();
    final customList = rows.map(_rowToTheme).toList();
    final all = [...MarginaliaThemeData.builtInThemes, ...customList];

    final savedId = await _db.getPreference(_activeThemeKey) ?? 'cottagecore';
    final active = all.firstWhere(
      (t) => t.id == savedId,
      orElse: () => MarginaliaThemeData.cottagecore,
    );

    if (mounted) {
      state = ThemeState(activeTheme: active, allThemes: all);
    }
  }

  Future<void> selectTheme(String themeId) async {
    final target = state.allThemes.firstWhere(
      (t) => t.id == themeId,
      orElse: () => MarginaliaThemeData.cottagecore,
    );
    await _db.setPreference(_activeThemeKey, target.id);
    state = ThemeState(activeTheme: target, allThemes: state.allThemes);
  }

  Future<MarginaliaThemeData> saveCustomTheme(MarginaliaThemeData theme) async {
    final now = DateTime.now();
    final id = theme.isBuiltIn ? _uuid.v4() : theme.id;
    final toSave = theme.copyWith(id: id, isBuiltIn: false);

    await _db.into(_db.customThemes).insertOnConflictUpdate(
          CustomThemesCompanion.insert(
            id: toSave.id,
            name: toSave.name,
            isBuiltIn: const Value(false),
            isDark: Value(toSave.isDark),
            primaryBg: toSave.primaryBg.toARGB32(),
            secondaryBg: toSave.secondaryBg.toARGB32(),
            cardBg: toSave.cardBg.toARGB32(),
            primaryAccent: toSave.primaryAccent.toARGB32(),
            secondaryAccent: toSave.secondaryAccent.toARGB32(),
            mutedPink: toSave.mutedPink.toARGB32(),
            warmBrown: toSave.warmBrown.toARGB32(),
            primaryText: toSave.primaryText.toARGB32(),
            secondaryText: toSave.secondaryText.toARGB32(),
            borderColor: toSave.borderColor.toARGB32(),
            highlightColor: toSave.highlightColor.toARGB32(),
            fontFamilyHeading: Value(toSave.fontFamilyHeading),
            fontFamilyBody: Value(toSave.fontFamilyBody),
            backgroundImagePath: Value(toSave.backgroundImagePath),
            backgroundOpacity: Value(toSave.backgroundOpacity),
            createdAt: now,
            updatedAt: now,
          ),
        );

    await _load();
    await selectTheme(toSave.id);
    return toSave;
  }

  Future<MarginaliaThemeData> duplicateTheme(MarginaliaThemeData source) async {
    final copy = source.copyWith(
      id: _uuid.v4(),
      name: '${source.name} Copy',
      isBuiltIn: false,
    );
    return saveCustomTheme(copy);
  }

  Future<void> renameTheme(String id, String newName) async {
    final existing = state.allThemes.where((t) => t.id == id && !t.isBuiltIn).firstOrNull;
    if (existing == null) return;
    await saveCustomTheme(existing.copyWith(name: newName.trim()));
  }

  Future<void> deleteTheme(String id) async {
    await (_db.delete(_db.customThemes)..where((t) => t.id.equals(id))).go();
    if (state.activeTheme.id == id) {
      await _db.setPreference(_activeThemeKey, 'cottagecore');
    }
    await _load();
  }

  MarginaliaThemeData _rowToTheme(CustomTheme row) {
    return MarginaliaThemeData(
      id: row.id,
      name: row.name,
      isBuiltIn: row.isBuiltIn,
      isDark: row.isDark,
      primaryBg: Color(row.primaryBg),
      secondaryBg: Color(row.secondaryBg),
      cardBg: Color(row.cardBg),
      primaryAccent: Color(row.primaryAccent),
      secondaryAccent: Color(row.secondaryAccent),
      mutedPink: Color(row.mutedPink),
      warmBrown: Color(row.warmBrown),
      primaryText: Color(row.primaryText),
      secondaryText: Color(row.secondaryText),
      borderColor: Color(row.borderColor),
      highlightColor: Color(row.highlightColor),
      fontFamilyHeading: row.fontFamilyHeading,
      fontFamilyBody: row.fontFamilyBody,
      backgroundImagePath: row.backgroundImagePath,
      backgroundOpacity: row.backgroundOpacity,
    );
  }
}

final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeState>((ref) {
  final db = ref.watch(databaseProvider);
  return ThemeNotifier(db);
});
