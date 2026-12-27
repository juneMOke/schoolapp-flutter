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
        final byName = _fold(a.name).compareTo(_fold(b.name));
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

  static String _fold(String text) =>
      CsvWriter.removeDiacritics(text).toLowerCase();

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

  /// Le site seul quand il suffit à distinguer l'école, sinon son nom.
  String get label => site.isEmpty ? shortName : site;

  /// « Gombe · Lukunga » : la commune, puis la province éducationnelle sans
  /// « Kinshasa- », que toutes répètent.
  String get place => [
    school.municipality,
    school.province?.replaceFirst(RegExp('^Kinshasa[- ]+'), ''),
  ].whereType<String>().where((t) => t.trim().isNotEmpty).join(' · ');

  /// Les deux premières lettres du mot qui distingue l'école : le dernier.
  String get initials {
    final words = CsvWriter.removeDiacritics(
      school.name,
    ).split(RegExp('[^A-Za-z0-9]+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '?';
    final word = words.last;
    return word.substring(0, word.length < 2 ? 1 : 2).toUpperCase();
  }
}
