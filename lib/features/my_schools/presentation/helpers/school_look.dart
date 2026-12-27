import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/export/csv_writer.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/my_schools/domain/my_schools.dart';

/// La couleur d'IDENTITÉ d'une école : elle dit laquelle, jamais comment elle
/// va (les états ont les leurs).
enum SchoolTint {
  blue(
    AppColors.schoolBlueStart,
    AppColors.schoolBlueEnd,
    AppColors.schoolBlueSolid,
  ),
  terracotta(
    AppColors.schoolTerracottaStart,
    AppColors.schoolTerracottaEnd,
    AppColors.schoolTerracottaSolid,
  ),
  green(
    AppColors.schoolGreenStart,
    AppColors.schoolGreenEnd,
    AppColors.schoolGreenSolid,
  ),
  plum(
    AppColors.schoolPlumStart,
    AppColors.schoolPlumEnd,
    AppColors.schoolPlumSolid,
  ),
  lake(
    AppColors.schoolLakeStart,
    AppColors.schoolLakeEnd,
    AppColors.schoolLakeSolid,
  ),
  bronze(
    AppColors.schoolBronzeStart,
    AppColors.schoolBronzeEnd,
    AppColors.schoolBronzeSolid,
  );

  /// Début et fin du dégradé de la bande.
  final Color start;
  final Color end;

  /// L'aplat des boutons, assez sombre pour un texte blanc.
  final Color solid;

  const SchoolTint(this.start, this.end, this.solid);

  LinearGradient get gradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [start, end],
  );
}

/// Ce qui se lit d'une école sans la mesurer : couleur, initiales, nom et site.
class SchoolLook {
  final MySchool school;
  final SchoolTint tint;

  const SchoolLook._(this.school, this.tint);

  /// Une teinte par école, attribuée dans l'ordre des noms : la même d'un écran
  /// à l'autre, quel que soit le tri affiché.
  static Map<String, SchoolLook> of(List<MySchool> schools) {
    final ordered = [...schools]
      ..sort((a, b) {
        final byName = fold(a.name).compareTo(fold(b.name));
        return byName != 0 ? byName : a.id.compareTo(b.id);
      });
    return {
      for (final (index, school) in ordered.indexed)
        school.id: SchoolLook._(
          school,
          SchoolTint.values[index % SchoolTint.values.length],
        ),
    };
  }

  /// À plat pour comparer. Les minuscules d'abord : la table des accents ne
  /// connaît qu'elles.
  static String fold(String text) =>
      CsvWriter.removeDiacritics(text.toLowerCase()).trim();

  /// « Complexe scolaire Eteelo · Gombe » → « Complexe scolaire Eteelo ».
  String get shortName => school.name.split('·').first.trim();

  /// Le site nommé après le point médian, sinon la commune.
  String get site {
    final parts = school.name.split('·');
    return parts.length > 1
        ? parts.last.trim()
        : school.municipality?.trim() ?? '';
  }

  /// « Gombe · Kinshasa-Lukunga », en entier.
  String get fullPlace => [?school.municipality, ?school.province].join(' · ');

  /// Le site seul quand le nom en porte un (« Limete »), sinon le nom.
  String get label => school.name.contains('·') ? site : shortName;

  /// Le promoteur règle son école ; un directeur, depuis l'école.
  bool get isPromoter => fold(school.title ?? '').startsWith('promot');

  /// Ce qui complète [label] sur une seconde ligne.
  String get detail => label == shortName ? place : shortName;

  /// « Gombe · Lukunga » : la commune, puis la province éducationnelle.
  String get place => [
    school.municipality,
    if (school.province case final province?) provinceName(province),
  ].whereType<String>().where((t) => t.trim().isNotEmpty).join(' · ');

  /// Sans « Kinshasa- », que toutes les provinces répètent.
  static String provinceName(String province) => province.trim().replaceFirst(
    RegExp('^Kinshasa[- ]+', caseSensitive: false),
    '',
  );

  /// Ce que le nom a de propre : « École Bonne Espérance » → « BE »,
  /// « Institut Kimia » → « KI », « … · Gombe » → « GO ».
  String get initials {
    final words = [
      for (final word in school.name.split('·').last.split(_notWord))
        if (word.isNotEmpty) word,
    ];
    if (words.isEmpty) return '?';
    final own = [
      for (final word in words)
        if (!_common.contains(fold(word))) word,
    ];
    final initials = own.length > 1
        ? '${own[0][0]}${own[1][0]}'
        : (own.firstOrNull ?? words.last);
    return initials.substring(0, initials.length < 2 ? 1 : 2).toUpperCase();
  }

  static final _notWord = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

  /// Les mots que portent la plupart des écoles.
  static const _common = {
    'ecole', 'complexe', 'groupe', 'scolaire', 'institut', 'college', //
    'lycee', 'maternelle', 'primaire', 'secondaire', //
    'l', 'd', 'la', 'le', 'les', 'de', 'du', 'des',
  };
}
