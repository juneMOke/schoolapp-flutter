import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/classes/ins_tdb_classes_cells.dart';

/// La grille commune à toutes les lignes du tableau : le libellé prend la
/// place libre, la pyramide et chaque nombre ont une largeur fixe, si bien
/// que les colonnes s'alignent d'un bloc à l'autre.
///
/// [compact] (sous 760) : cycle · filles/garçons · effectif seulement.
class InsTdbRowLayout {
  final bool compact;
  final List<InsTdbCountColumn> columns;

  const InsTdbRowLayout({required this.compact, required this.columns});

  /// Le liseré et la marge de chaque bloc.
  static const double inset = AppSpacing.md + AppDimensions.insTdbPointAccent;

  /// Le retrait d'une classe sous son cycle : après le chevron.
  static const double classIndent =
      AppDimensions.insTdbChevronBox + AppSpacing.md;

  double get mirrorWidth => compact
      ? AppDimensions.insTdbColMirrorCompact
      : AppDimensions.insTdbColMirror;

  double get numberWidth => compact
      ? AppDimensions.insTdbColNumberCompact
      : AppDimensions.insTdbColNumber;

  List<InsTdbCountColumn> get shown =>
      compact ? const [InsTdbCountColumn.total] : columns;

  /// En deçà, le tableau défile de côté (960 × 600, §4.2).
  double get minWidth =>
      inset +
      AppSpacing.md +
      (compact
          ? AppDimensions.insTdbColLabelMin / 2
          : AppDimensions.insTdbColLabelMin) +
      mirrorWidth +
      numberWidth * shown.length;

  Widget row({
    required Widget label,
    required Widget mirror,
    required List<Widget> counts,
    bool barMirror = false,
  }) => Padding(
    padding: const EdgeInsetsDirectional.only(start: inset, end: AppSpacing.md),
    child: Row(
      children: [
        Expanded(child: label),
        SizedBox(
          width: mirrorWidth,
          // La petite pyramide du téléphone rétrécit avec le texte agrandi
          // plutôt que de déborder de sa colonne.
          child: compact && barMirror
              ? FittedBox(fit: BoxFit.scaleDown, child: mirror)
              : mirror,
        ),
        for (final c in counts)
          SizedBox(
            width: numberWidth,
            child: Center(child: c),
          ),
      ],
    ),
  );
}
