import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';

/// Un champ posé dans une [WizardFieldsGrid].
///
/// [fullWidth] force le champ à occuper toute la ligne (utile pour un champ
/// large : adresse complémentaire, tableau en lecture seule, etc.).
class WizardGridField {
  final Widget child;
  final bool fullWidth;

  /// Colonnes occupées sur une grille de trois (1 par défaut).
  final int span;

  const WizardGridField(this.child, {this.fullWidth = false, this.span = 1});
}

/// Seuil de trois colonnes propre à une zone (opt-in) : l'assistant v2 pose
/// ses champs dans une carte plus étroite que le parcours v1 et passe à trois
/// colonnes plus tôt. Sans lui, la grille garde son seuil d'origine.
class WizardFieldsGridScope extends InheritedWidget {
  final double threeColumnMin;

  /// Seuil de deux colonnes propre à la zone ; celui du socle sinon.
  final double? twoColumnMin;

  const WizardFieldsGridScope({
    super.key,
    required this.threeColumnMin,
    this.twoColumnMin,
    required super.child,
  });

  static double? threeColumnMinOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<WizardFieldsGridScope>()
      ?.threeColumnMin;

  static double? twoColumnMinOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<WizardFieldsGridScope>()
      ?.twoColumnMin;

  @override
  bool updateShouldNotify(WizardFieldsGridScope old) =>
      old.threeColumnMin != threeColumnMin || old.twoColumnMin != twoColumnMin;
}

/// Grille de champs responsive des étapes d'inscription.
///
/// Le nombre de colonnes s'adapte à la largeur disponible : 1 sur petit écran,
/// 2 en moyen, 3 en large. Les champs Eteelo (sans largeur propre) sont posés
/// dans des cases de largeur égale ; un champ [WizardGridField.fullWidth]
/// occupe toute la ligne.
class WizardFieldsGrid extends StatelessWidget {
  final List<WizardGridField> fields;
  final double spacing;
  final double runSpacing;

  /// Plafond de colonnes (ex. 2 pour grouper les champs deux à deux même quand
  /// la largeur permettrait 3 colonnes).
  final int maxColumns;

  const WizardFieldsGrid({
    super.key,
    required this.fields,
    this.spacing = 16,
    this.runSpacing = 16,
    this.maxColumns = 3,
  });

  /// Seuils de colonnes (sur la largeur disponible à l'intérieur de la carte).
  static int columnsForWidth(
    double width, {
    double? threeColumnMin,
    double? twoColumnMin,
  }) {
    if (width >= (threeColumnMin ?? AppBreakpoints.formGridThreeColMin)) {
      return 3;
    }
    if (width >= (twoColumnMin ?? AppBreakpoints.formGridTwoColMin)) return 2;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = columnsForWidth(
          width,
          threeColumnMin: WizardFieldsGridScope.threeColumnMinOf(context),
          twoColumnMin: WizardFieldsGridScope.twoColumnMinOf(context),
        ).clamp(1, maxColumns);
        final itemWidth = (width - (columns - 1) * spacing) / columns;

        // Tab suit l'ordre des champs. L'ordre par défaut se lit à l'écran,
        // et s'y trompe : une liste, plus haute qu'une zone de texte, passait
        // avant le champ à sa gauche.
        return FocusTraversalGroup(
          policy: WidgetOrderTraversalPolicy(),
          child: Wrap(
            spacing: spacing,
            runSpacing: runSpacing,
            children: [
              for (final field in fields)
                SizedBox(
                  width: field.fullWidth
                      ? width
                      : columns < 3
                      ? itemWidth
                      : itemWidth * field.span + spacing * (field.span - 1),
                  child: field.child,
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Une rangée de cartes d'égale hauteur quand elles tiennent toutes côte à
/// côte ; sinon, la grille habituelle.
class WizardEqualCards extends StatelessWidget {
  final List<Widget> cards;
  final double spacing;

  const WizardEqualCards({super.key, required this.cards, this.spacing = 12});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = WizardFieldsGrid.columnsForWidth(
        constraints.maxWidth,
        threeColumnMin: WizardFieldsGridScope.threeColumnMinOf(context),
      );
      if (columns < cards.length) {
        return WizardFieldsGrid(
          spacing: spacing,
          runSpacing: spacing,
          fields: [for (final c in cards) WizardGridField(c)],
        );
      }
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, c) in cards.indexed) ...[
              if (i > 0) SizedBox(width: spacing),
              Expanded(child: c),
            ],
            // Deux cartes sur une grille de trois gardent leur largeur.
            for (var i = cards.length; i < columns; i++) ...[
              SizedBox(width: spacing),
              const Spacer(),
            ],
          ],
        ),
      );
    },
  );
}
