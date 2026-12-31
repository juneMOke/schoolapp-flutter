import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_row_motion.dart';
import 'package:school_app_flutter/core/components/tables/data_table_tone.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_gap.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_row_scope.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_rule.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table_cards.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_frozen_column.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_min_width_scroll.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_overflow_text.dart';

/// Une rangée de cellules aux largeurs partagées par l'en-tête et les lignes :
/// `null` = la colonne qui prend le reste.
///
/// Sous un [EteeloFrozenColumn], la première cellule reste à l'écran quand le
/// tableau défile de côté, posée sur [frozenBackground].
class EteeloColumns extends StatelessWidget {
  final List<double?> widths;
  final List<Widget> cells;

  /// Fond de la cellule figée : il masque les colonnes qui passent dessous.
  final Color frozenBackground;

  /// Marge gauche de la rangée qui porte ces cellules, que le masque couvre.
  final double frozenInset;

  /// Marge du haut et du bas de cette rangée ; `null` : [frozenInset]. Au-delà
  /// de la sienne, le masque mordrait sur les lignes voisines.
  final double? frozenOverflow;

  const EteeloColumns({
    super.key,
    required this.widths,
    required this.cells,
    this.frozenBackground = AppColors.surfaceRaised,
    this.frozenInset = AppSpacing.sm,
    this.frozenOverflow,
  }) : assert(widths.length == cells.length);

  Widget _sized(
    int index,
    Widget cell,
    EteeloColumnRule? rule,
    EteeloColumnGap? gap,
  ) {
    // Le filet écarte déjà ses deux voisines ; ailleurs, un montant et la
    // colonne alignée à gauche qui le suit.
    final padding = rule?.paddingOf(index) ?? gap?.paddingOf(index);
    final spaced = padding == null
        ? cell
        : Padding(padding: padding, child: cell);
    return widths[index] == null
        ? Expanded(child: spaced)
        : SizedBox(width: widths[index], child: spaced);
  }

  @override
  Widget build(BuildContext context) {
    final rule = EteeloColumnRule.maybeOf(context);
    final gap = EteeloColumnGap.maybeOf(context);
    Widget sized(int index, Widget cell) => _sized(index, cell, rule, gap);
    final frozen = EteeloFrozenColumn.maybeOf(context);
    if (frozen == null || !frozen.active) {
      return Row(
        children: [for (final (i, cell) in cells.indexed) sized(i, cell)],
      );
    }
    // Disposée de droite à gauche, la rangée peint sa première cellule en
    // DERNIER : translatée du décalage, elle passe par-dessus les montants,
    // et reçoit les appuis la première. Aucune copie : la cellule reste
    // celle qu'on lit et qu'on trouve, et elle seule donne sa hauteur.
    return Row(
      textDirection: TextDirection.rtl,
      children: [
        for (var i = cells.length - 1; i > 0; i--) sized(i, cells[i]),
        sized(0, _frozenLead(frozen)),
      ],
    );
  }

  Widget _frozenLead(EteeloFrozenColumn frozen) => AnimatedBuilder(
    animation: frozen.controller,
    builder: (context, child) =>
        Transform.translate(offset: Offset(frozen.offset, 0), child: child),
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        // Le masque déborde sur les marges de la rangée : sans lui, les
        // montants transparaissaient sur ses 8 dp de gauche. ⚠️ Il suit la
        // hauteur de la cellule figée : une colonne voisine plus haute
        // qu'elle laisserait voir ce qui passe au-dessus et au-dessous.
        Positioned(
          left: -frozenInset,
          top: -(frozenOverflow ?? frozenInset),
          bottom: -(frozenOverflow ?? frozenInset),
          right: 0,
          child: ColoredBox(color: frozenBackground),
        ),
        Align(alignment: Alignment.centerLeft, child: cells.first),
      ],
    ),
  );
}

/// Un tableau à colonnes fixes (récapitulatifs du Pointage et de l'appel,
/// livre de paie, avances, historique) : un en-tête gris, des lignes
/// filetées, et un défilement horizontal sous [minWidth]
/// ([EteeloMinWidthScroll]).
class EteeloColumnTable extends StatefulWidget {
  final double minWidth;
  final List<double?> widths;
  final List<String> headers;

  /// Colonnes dont l'en-tête s'aligne à droite (montants).
  final Set<int> endAligned;
  final int rowCount;
  final Widget Function(BuildContext context, int index) row;

  /// Une ligne de pied (total), facultative.
  final Widget? footer;

  /// La première colonne (qui, de quoi) reste à l'écran quand le tableau
  /// défile de côté (cf. [EteeloFrozenColumn]).
  final bool frozenFirstColumn;

  /// Habillage teinté : bandeau d'en-tête plein, zébrure, cadre. `null` — le
  /// défaut — garde l'en-tête gris historique.
  final DataTableTone? tone;

  /// Sous cette largeur reçue, une carte par ligne
  /// ([EteeloColumnTableCards]) ; `null` — le défaut — : toujours en colonnes,
  /// défilement de côté sous [minWidth].
  ///
  /// ⚠️ Avec un seuil, [row] rend l'[EteeloColumnTableRow] elle-même (au
  /// besoin sous un [Column] ou un [Semantics]) : un widget qui la bâtit dans
  /// son propre `build` n'est pas reconnu et reste en colonnes.
  final double? cardsBelow;

  /// Un filet vertical après cette colonne, sur toute la hauteur du tableau :
  /// il sépare deux groupes de colonnes. `null` — le défaut — : aucun.
  final int? ruleAfter;

  /// Le tableau mis en avant : posé sur une carte blanche, ombrée et
  /// arrondie, son en-tête collé au cadre. Faux — le défaut — : à plat.
  final bool raised;

  /// Des cellules d'en-tête qui ne sont pas du texte (une case « tout
  /// sélectionner »), par colonne ; elles remplacent [headers] à cet index.
  /// Vide — le défaut — : tout l'en-tête est du texte.
  final Map<int, Widget> headerWidgets;

  /// Marge de l'en-tête ; les lignes prennent la leur
  /// ([EteeloColumnTableRow.padding]).
  final EdgeInsets headerPadding;

  /// Le tableau occupe toute la largeur d'une carte : ni cadre à lui, ni
  /// en-tête arrondi. Faux par défaut.
  final bool flush;

  const EteeloColumnTable({
    super.key,
    required this.minWidth,
    required this.widths,
    required this.headers,
    required this.rowCount,
    required this.row,
    this.endAligned = const {},
    this.footer,
    this.frozenFirstColumn = false,
    this.tone,
    this.cardsBelow,
    this.ruleAfter,
    this.raised = false,
    this.headerWidgets = const {},
    this.headerPadding = const EdgeInsets.all(AppSpacing.sm),
    this.flush = false,
  });

  @override
  State<EteeloColumnTable> createState() => _EteeloColumnTableState();
}

class _EteeloColumnTableState extends State<EteeloColumnTable> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// La colonne figée dans la largeur plancher : la sienne, ou ce que les
  /// autres laissent (moins les marges de la rangée).
  double get _frozenWidth {
    final own = widget.widths.first;
    if (own != null) return own;
    final others = widget.widths
        .skip(1)
        .fold<double>(0, (sum, width) => sum + (width ?? 0));
    return widget.minWidth - others - 2 * AppSpacing.sm;
  }

  List<Widget> _rows(BuildContext context) => [
    for (var index = 0; index < widget.rowCount; index++)
      EteeloColumnRowScope(
        zebra: index.isOdd ? widget.tone?.zebra : null,
        child: Builder(builder: (context) => widget.row(context, index)),
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final cardsBelow = widget.cardsBelow;
    if (cardsBelow == null) return _table(context);
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth < cardsBelow
          ? EteeloColumnTableCards(
              headers: widget.headers,
              rows: [
                for (var index = 0; index < widget.rowCount; index++)
                  widget.row(context, index),
              ],
              footer: widget.footer,
              tone: widget.tone,
            )
          : _table(context),
    );
  }

  Widget _table(BuildContext context) {
    final tone = widget.tone;
    final headerBackground = tone?.header ?? AppColors.surfaceAlt;
    final table = EteeloMinWidthScroll(
      minWidth: widget.minWidth,
      controller: _scroll,
      child: Column(
        children: [
          Container(
            padding: widget.headerPadding,
            decoration: BoxDecoration(
              color: headerBackground,
              borderRadius: widget.raised || widget.flush
                  ? null
                  : AppRadius.brSm,
            ),
            child: EteeloColumns(
              widths: widget.widths,
              frozenBackground: headerBackground,
              cells: [
                for (final (index, text) in widget.headers.indexed)
                  widget.headerWidgets[index] ??
                      EteeloOverflowText(
                        text.toUpperCase(),
                        textAlign: widget.endAligned.contains(index)
                            ? TextAlign.end
                            : TextAlign.start,
                        style: AppTypography.labelSmall.copyWith(
                          color: tone?.headerInk ?? AppColors.textMutedAa,
                          // Titres en gras partout (recette 15/12).
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ],
            ),
          ),
          ..._rows(context),
          ?widget.footer,
        ],
      ),
    );
    final ruleAfter = widget.ruleAfter;
    final gapped = EteeloColumnGap(endAligned: widget.endAligned, child: table);
    final ruled = ruleAfter == null
        ? gapped
        : EteeloColumnRule(
            after: ruleAfter,
            widths: widget.widths,
            color: tone?.border ?? AppColors.border,
            child: gapped,
          );
    final framed = widget.raised
        ? DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surfaceRaised,
              borderRadius: AppRadius.brLg,
              border: Border.all(color: tone?.border ?? AppColors.border),
              boxShadow: AppElevation.shadowCard,
            ),
            child: ClipRRect(borderRadius: AppRadius.brLg, child: ruled),
          )
        : tone == null || widget.flush
        ? ruled
        : DecoratedBox(decoration: tone.frame, child: ruled);
    if (!widget.frozenFirstColumn) return framed;
    return LayoutBuilder(
      builder: (context, constraints) => EteeloFrozenColumn(
        controller: _scroll,
        width: _frozenWidth,
        active: constraints.maxWidth < widget.minWidth,
        child: framed,
      ),
    );
  }
}

/// Une ligne de [EteeloColumnTable] : filet bas, toucher facultatif.
class EteeloColumnTableRow extends StatefulWidget {
  final List<double?> widths;
  final List<Widget> cells;
  final VoidCallback? onTap;
  final Color? background;

  /// Encre des noms de colonne quand la ligne devient une carte
  /// ([EteeloColumnTableCards]) : à donner avec un [background] foncé (une
  /// ligne de total du ton de l'en-tête). `null` — le défaut — : gris atténué.
  final Color? labelInk;

  /// Un liseré à gauche de la ligne (élève coché, Première inscription v2).
  /// `null` — le défaut — : aucun.
  final Color? accent;

  /// Le même liseré, seulement sous la souris (calendrier de présence du
  /// personnel) ; demande un [hoverBackground]. `null` — le défaut — : aucun.
  final Color? hoverAccent;

  /// Le fond de la ligne sous la souris, qui s'installe en douceur, avec le
  /// curseur main sur une ligne qui s'ouvre ; les cellules savent qu'elle
  /// est survolée par [EteeloColumnRowHover.of]. `null` — le défaut — : le
  /// seul voile de l'`InkWell`, comme avant.
  final Color? hoverBackground;

  /// Le contour de la ligne qui a le focus du clavier (or doux, 3 px à
  /// l'intérieur, Première inscription v2.1 M3). `null` — le défaut — : le
  /// voile de focus de l'`InkWell`, comme avant.
  final Color? focusOutline;

  /// L'éclat de la ligne touchée par un geste ([EteeloRowFlash]) : la
  /// couleur du geste, rejoué à chaque [flashTrigger]. `null` — le défaut —
  /// : aucun.
  final Color? flash;
  final Object? flashTrigger;

  /// Marge de la rangée.
  final EdgeInsets padding;

  const EteeloColumnTableRow({
    super.key,
    required this.widths,
    required this.cells,
    this.onTap,
    this.background,
    this.labelInk,
    this.accent,
    this.hoverAccent,
    this.hoverBackground,
    this.focusOutline,
    this.flash,
    this.flashTrigger,
    this.padding = const EdgeInsets.all(AppSpacing.sm),
  });

  /// Le style des chiffres d'une cellule : tabulaires, pour qu'ils
  /// s'alignent d'une ligne à l'autre.
  static TextStyle figures({Color? color, bool strong = false}) =>
      (strong ? AppTypography.labelLarge : AppTypography.bodyMedium).copyWith(
        color: color ?? AppColors.textPrimary,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  @override
  State<EteeloColumnTableRow> createState() => _EteeloColumnTableRowState();
}

class _EteeloColumnTableRowState extends State<EteeloColumnTableRow> {
  bool _hovered = false;
  bool _focused = false;

  // Le fond est porté par le `Material` et non par le `Container` : l'encre
  // de l'`InkWell` (survol, focus, appui) se peint SOUS l'enfant, et un fond
  // opaque posé dessus la masquait — la ligne ne réagissait plus à rien.
  @override
  Widget build(BuildContext context) {
    final hover = widget.hoverBackground != null;
    final lifted = hover && _hovered;
    final base = widget.background ?? EteeloColumnRowScope.zebraOf(context);
    // Un fond voulu (ligne cochée, ligne éclairée) prime sur le survol, comme
    // une ligne sélectionnée de [DataTableRowItem].
    final background = lifted && widget.background == null
        ? widget.hoverBackground
        : base;
    final accent = lifted ? widget.hoverAccent ?? widget.accent : widget.accent;
    final outline = widget.focusOutline;
    final motion = !MediaQuery.disableAnimationsOf(context);
    final ring =
        outline != null &&
        _focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    Widget material(Color? color) => Material(
      type: color == null && !hover
          ? MaterialType.transparency
          : MaterialType.canvas,
      color: color ?? (hover ? Colors.transparent : null),
      animationDuration: motion ? AppMotion.micro : Duration.zero,
      child: InkWell(
        onTap: widget.onTap,
        hoverColor: hover ? Colors.transparent : null,
        focusColor: outline != null ? Colors.transparent : null,
        onFocusChange: outline == null
            ? null
            : (focused) => setState(() => _focused = focused),
        child: EteeloColumnRule.under(
          context,
          child: Container(
            padding: widget.padding,
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            foregroundDecoration: ring
                ? BoxDecoration(
                    border: Border.all(
                      color: outline,
                      width: AppDimensions.rowFocusRing,
                    ),
                  )
                // Vide plutôt que nul : une couche qui va et vient au survol
                // remonterait les cellules, et l'appui en cours se perdrait.
                : accent == null
                ? const BoxDecoration()
                : BoxDecoration(
                    border: Border(
                      left: BorderSide(
                        color: accent,
                        width: AppDimensions.tableRowAccentWidth,
                      ),
                    ),
                  ),
            child: EteeloColumns(
              widths: widget.widths,
              cells: widget.cells,
              frozenBackground: color ?? AppColors.surfaceRaised,
              frozenOverflow: math.min(widget.padding.top, AppSpacing.sm),
            ),
          ),
        ),
      ),
    );
    // Une ligne à survol : son fond s'installe en douceur (M3, 180 ms).
    final row = hover && motion
        ? TweenAnimationBuilder<Color?>(
            tween: ColorTween(end: background ?? Colors.transparent),
            duration: AppMotion.medium,
            curve: AppMotion.outCurve,
            builder: (context, color, _) => material(color),
          )
        : material(background);
    final flashed = widget.flash == null
        ? row
        : EteeloRowFlash(
            color: widget.flash,
            trigger: widget.flashTrigger,
            child: row,
          );
    if (!hover) return flashed;
    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : MouseCursor.defer,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: EteeloColumnRowHover(hovered: lifted, child: flashed),
    );
  }
}

/// Dit aux cellules d'une [EteeloColumnTableRow] que la souris la survole
/// (l'œil de la maquette se remplit). `false` hors d'une ligne à survol.
class EteeloColumnRowHover extends InheritedWidget {
  final bool hovered;

  const EteeloColumnRowHover({
    super.key,
    required this.hovered,
    required super.child,
  });

  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<EteeloColumnRowHover>()
          ?.hovered ??
      false;

  @override
  bool updateShouldNotify(EteeloColumnRowHover old) => old.hovered != hovered;
}
