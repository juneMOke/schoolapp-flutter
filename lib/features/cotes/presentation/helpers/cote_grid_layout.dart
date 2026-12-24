import 'dart:math' as math;
import 'dart:ui';

import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/course_domain_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';

/// Les largeurs de la grille pour une largeur reçue et un jeu de colonnes.
class CoteGridMetrics {
  final double courseWidth;
  final double minCourseWidth;
  final double noteWidth;
  final double groupWidth;

  /// Ce que le total demande au moins ; il prend aussi la place libre.
  final double totalWidth;
  final double centerWidth;

  /// Au téléphone, les cases passent sous le nom du cours : la zone des notes
  /// n'existe pas.
  final bool phone;
  final bool dense;

  const CoteGridMetrics._({
    required this.courseWidth,
    required this.minCourseWidth,
    required this.noteWidth,
    required this.groupWidth,
    required this.totalWidth,
    required this.centerWidth,
    required this.phone,
    required this.dense,
  });

  /// [textScale] : les colonnes de chiffres grandissent avec le texte, sinon un
  /// « 119,75 » n'y tient plus à ×1,3. [longestCourse] est la largeur du nom de
  /// cours le plus long, à cette échelle : la colonne des cours s'y ajuste.
  factory CoteGridMetrics.of(
    double width,
    List<CoteColumn> columns, {
    double textScale = 1,
    double longestCourse = 0,
  }) {
    final count = columns.length;
    final dense = count > 6;
    final phone = width < AppBreakpoints.coteGridPhoneMax;
    final minCourseWidth = phone
        ? AppDimensions.coteCourseColumnPhone
        : dense
        ? AppDimensions.coteCourseColumnDense
        : AppDimensions.coteCourseColumn;
    final noteWidth =
        textScale *
        (dense
            ? AppDimensions.coteNoteColumnDense
            : count <= 4
            ? AppDimensions.coteNoteColumn
            : AppDimensions.coteNoteColumnMedium);
    final groupWidth =
        textScale *
        (dense
            ? AppDimensions.coteGroupColumnDense
            : AppDimensions.coteGroupColumn);
    final totalWidth =
        textScale *
        (dense || phone
            ? AppDimensions.coteTotalColumnDense
            : AppDimensions.coteTotalColumn);
    final centerWidth = phone
        ? 0.0
        : columns.fold<double>(
            0,
            (sum, c) => sum + (c.isGroupTotal ? groupWidth : noteWidth),
          );
    final wanted = math.min(
      longestCourse + _courseFrame,
      AppDimensions.coteCourseColumnMax,
    );
    final room = width - centerWidth - totalWidth;
    return CoteGridMetrics._(
      courseWidth: phone
          ? minCourseWidth
          : math.max(minCourseWidth, math.min(wanted, room)),
      minCourseWidth: minCourseWidth,
      noteWidth: noteWidth,
      groupWidth: groupWidth,
      totalWidth: totalWidth,
      centerWidth: centerWidth,
      phone: phone,
      dense: dense,
    );
  }

  /// Ce qui entoure le nom d'un cours : la marge, la marque, l'écart, et le
  /// bord droit.
  static const _courseFrame =
      AppDimensions.coteGridEdge +
      AppDimensions.coteCourseMarkWidth +
      AppDimensions.coteCourseMarkGap +
      AppDimensions.coteCourseMarkGap;

  double widthOf(CoteColumn column) =>
      column.isGroupTotal ? groupWidth : noteWidth;

  /// Sous cette largeur, la zone des notes défile de côté.
  double get minGridWidth => minCourseWidth + centerWidth + totalWidth;
}

/// La liste des élèves n'est montrée que si la grille tient à côté, sans
/// défilement. Une fois masquée, elle attend [AppDimensions.coteListHysteresis]
/// de marge pour revenir.
bool coteListVisible({
  required double width,
  required List<CoteColumn> columns,
  required bool wasVisible,
  double textScale = 1,
}) {
  if (width < AppBreakpoints.coteGridCompactMax) return false;
  final gridWidth =
      width - AppDimensions.coteListPanelWidth - AppDimensions.coteListGap;
  final needed = CoteGridMetrics.of(
    gridWidth,
    columns,
    textScale: textScale,
  ).minGridWidth;
  return gridWidth >=
      needed + (wasVisible ? 0 : AppDimensions.coteListHysteresis);
}

/// La teinte d'un domaine du bulletin, par rotation.
class CoteTone {
  final Color ink;
  final Color soft;

  const CoteTone(this.ink, this.soft);

  /// La ligne survolée : à peine teintée, les cases blanches s'en détachent.
  Color get wash => soft.withValues(alpha: 0.5);

  /// Le trait qui ouvre la ligne d'un cours : un FOND, nommé comme tel, et
  /// non l'encre du domaine dosée dans le widget.
  Color get mark => ink.withValues(alpha: 0.55);
}

/// La rotation des domaines est celle de [CourseDomainTones] : un domaine a la
/// même couleur ici et dans l'emploi du temps (EDT Q12).
final List<CoteTone> _tones = [
  for (final tone in CourseDomainTones.palette) CoteTone(tone.ink, tone.soft),
];

/// Une ligne de la grille.
sealed class CoteGridRow {
  final CoteTone tone;

  const CoteGridRow(this.tone);

  /// Stable d'un pliage à l'autre.
  String get id;
}

/// La bande d'un domaine (profondeur 0) ou d'une branche : son nom, et la
/// somme de chaque colonne quand elle en dit plus que ses lignes.
final class CoteRubriqueRow extends CoteGridRow {
  final CoteRubrique rubrique;
  final int depth;
  final bool collapsed;
  final bool showsSum;

  const CoteRubriqueRow(
    this.rubrique,
    this.depth,
    CoteTone tone, {
    this.collapsed = false,
    this.showsSum = true,
  }) : super(tone);

  bool get isDomain => depth == 0;

  @override
  String get id => 'titre|${rubrique.id}';
}

final class CoteCourseRow extends CoteGridRow {
  final CoteCours cours;

  /// La dernière de sa rubrique : un blanc la ferme, sans filet.
  final bool last;

  const CoteCourseRow(this.cours, CoteTone tone, {this.last = false})
    : super(tone);

  @override
  String get id => 'cours|${cours.coursId}';
}

/// L'arbre du barème mis à plat, dans l'ordre du bulletin. Un nœud sans libellé
/// (grille plate) n'a pas de ligne : ses cours passent directement. Une rubrique
/// de [collapsed] se réduit à sa bande, somme comprise.
List<CoteGridRow> coteGridRows(
  List<CoteRubrique> rubriques, {
  Set<String> collapsed = const {},
}) {
  final rows = <CoteGridRow>[];

  void visit(CoteRubrique rubrique, int depth, CoteTone tone) {
    final label = rubrique.label;
    final labelled = label != null && label.trim().isNotEmpty;
    final folded = labelled && collapsed.contains(rubrique.id);
    if (labelled) {
      rows.add(
        CoteRubriqueRow(
          rubrique,
          depth,
          tone,
          collapsed: folded,
          // Une branche d'un seul cours répéterait la ligne de ce cours.
          showsSum: depth == 0 || folded || rubrique.allCours.length > 1,
        ),
      );
    }
    if (folded) return;
    for (final (i, cours) in rubrique.cours.indexed) {
      rows.add(
        CoteCourseRow(cours, tone, last: i == rubrique.cours.length - 1),
      );
    }
    for (final sous in rubrique.sousRubriques) {
      visit(sous, labelled ? depth + 1 : depth, tone);
    }
  }

  for (var i = 0; i < rubriques.length; i++) {
    visit(rubriques[i], 0, _tones[i % _tones.length]);
  }
  return rows;
}

/// Un score sous la moitié du maximum. Comparé sur les points, pas sur un
/// pourcentage arrondi : 9,9/20 échoue. Sans maximum, rien à juger.
bool coteScoreFails(int obtained, int max) => max > 0 && obtained * 2 < max;

/// L'encre d'une note : rouge sous la moitié du maximum, vert dès la moitié.
/// `null` sans note ou sans maximum : rien à juger.
Color? coteScoreInk(int? obtained, int max) {
  if (obtained == null || max <= 0) return null;
  return coteScoreFails(obtained, max) ? AppColors.error : AppColors.vertSavane;
}

/// Une note sous la moitié est aussi soulignée, comme au bulletin papier : le
/// rouge seul ne se lit ni par un daltonien ni sur une impression en gris.
TextDecoration? coteScoreMark(int? obtained, int max) =>
    obtained != null && coteScoreFails(obtained, max)
    ? TextDecoration.underline
    : null;

/// Le seuil du vert d'un pourcentage (maquette v2).
const _goodPercent = 70;

/// L'encre d'un pourcentage : rouge sous la moitié, bleu dès la moitié, vert
/// dès 70 %. Comparé sur les points, pas sur un pourcentage arrondi : 9,9/20
/// échoue. `null` sans maximum : rien à juger.
Color? cotePercentInk(int obtained, int max) {
  if (max <= 0) return null;
  if (obtained * 2 < max) return AppColors.error;
  return obtained * 100 >= max * _goodPercent
      ? AppColors.vertSavane
      : AppColors.bleuArdoise;
}
