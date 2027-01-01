import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_focus_registry.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_grid_layout.dart';

/// Les hauteurs communes aux trois zones : leurs lignes s'alignent parce
/// qu'elles les partagent, y compris avec le texte agrandi.
class CoteGridHeights {
  final double scale;

  /// La case : compacte à la souris, 48 dp au doigt.
  final double cellBase;

  /// Le nombre de rangs de cases sous le nom d'un cours, au téléphone.
  final int phoneCellRows;

  const CoteGridHeights(
    this.scale, {
    required this.cellBase,
    this.phoneCellRows = 0,
  });

  double get header => AppDimensions.coteRowHeader * scale;
  double get group => AppDimensions.coteRowGroup * scale;
  double get band => AppDimensions.coteRowBand * scale;
  double get cell => cellBase * scale;

  /// Le nom du cours et son total, sans les cases du téléphone.
  double get courseHead =>
      ((phoneCellRows > 0 ? AppDimensions.coteCell : cellBase) +
          AppDimensions.coteRowCoursePadding) *
      scale;
  double get phoneCellRow =>
      AppDimensions.cotePhoneCellCaption * scale +
      cell +
      AppDimensions.cotePhoneCellsGap;
  double get course => courseHead + phoneCellRows * phoneCellRow;
  double get maxima => AppDimensions.coteRowMaxima * scale;
  double get total => AppDimensions.coteRowTotal * scale;
  double get percent => AppDimensions.coteRowPercent * scale;

  double of(CoteGridRow row) => switch (row) {
    CoteRubriqueRow() => band,
    final CoteCourseRow r =>
      course + (r.last ? AppDimensions.coteRowGroupGap : 0),
  };
}

/// Tout ce que les trois zones se partagent.
class CoteGridContext {
  final CoteClasse classe;
  final List<CoteColumn> columns;
  final List<CoteColumn> year;
  final List<CoteCours> cours;
  final List<CoteGridRow> rows;
  final String studentId;
  final CoteGridMetrics metrics;
  final CoteGridHeights heights;
  final CoteFocusRegistry registry;
  final CoteMove enterMove;

  /// Le cours survolé : les trois zones d'une ligne s'éclairent ensemble.
  final ValueNotifier<String?> hoveredCours;

  /// La hauteur de la bande d'aide qui flotte en bas de la page : la case qui
  /// prend le focus se montre au-dessus d'elle, pas dessous.
  final ValueNotifier<double> hintBandHeight;
  final ValueChanged<String> onToggleRubrique;

  /// Les clés des cases : tourner le téléphone les change de place, pas le
  /// focus ni la frappe en cours.
  final Map<String, GlobalKey> cellKeys;

  const CoteGridContext({
    required this.classe,
    required this.columns,
    required this.year,
    required this.cours,
    required this.rows,
    required this.studentId,
    required this.metrics,
    required this.heights,
    required this.registry,
    required this.enterMove,
    required this.hoveredCours,
    required this.hintBandHeight,
    required this.onToggleRubrique,
    required this.cellKeys,
  });

  /// Une colonne de total de groupe : la portée est l'année.
  bool get hasGroupTotals => columns.any((c) => c.isGroupTotal);

  /// Le bandeau des groupes au-dessus des titres ; pas au téléphone, qui n'a
  /// pas de colonnes de notes.
  bool get showsGroups => hasGroupTotals && !metrics.phone;

  double get rowsTop => (showsGroups ? heights.group : 0) + heights.header;

  double get footHeight =>
      heights.maxima + heights.total + (showsGroups ? heights.percent : 0);

  GlobalKey cellKey(CoteCours cours, CoteColumn column) =>
      cellKeys.putIfAbsent('${cours.coursId}|${column.id}', GlobalKey.new);
}
