import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_format.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que montrent les cases d'une branche.
enum PalmaresCellMode { notes, percents, both }

/// Une case de la grille : un filet clair à droite et en bas. Les deux côtés
/// de la grille (figé, défilant) en sont faits, aux mêmes hauteurs ; l'en-tête
/// pose en bas le filet bleu profond de la maquette ([bottom]).
class PalmaresGridBox extends StatelessWidget {
  final double width;
  final double height;
  final Color? color;
  final Alignment alignment;
  final EdgeInsetsGeometry padding;
  final BorderSide? bottom;
  final BorderSide? top;

  /// Le filet vertical à droite ; sans lui, la case tient à la suivante.
  final bool divider;
  final Widget child;

  const PalmaresGridBox({
    super.key,
    required this.width,
    required this.height,
    required this.child,
    this.color,
    this.alignment = Alignment.center,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
    this.bottom,
    this.top,
    this.divider = true,
  });

  static const rule = BorderSide(
    color: AppColors.border,
    width: AppDimensions.palmaresGridRule,
  );

  /// Le filet sous l'en-tête des colonnes.
  static const headerRule = BorderSide(
    color: AppColors.bleuProfond,
    width: AppDimensions.rplGridHeaderRule,
  );

  /// Le fond gris froid des en-têtes (celui de Résultats par classe).
  static const headerSurface = AppColors.rtbGroupSurface;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    padding: padding,
    alignment: alignment,
    decoration: BoxDecoration(
      color: color,
      border: Border(
        right: divider ? rule : BorderSide.none,
        bottom: bottom ?? rule,
        top: top ?? BorderSide.none,
      ),
    ),
    child: child,
  );
}

/// L'intitulé d'une colonne : le nom en entier (deux lignes au plus) et,
/// dessous, son maximum en gris ; « ▾ » quand la colonne classe la grille.
class PalmaresHeaderLabel extends StatelessWidget {
  static final titleStyle = AppTypography.labelMedium.copyWith(
    color: AppColors.bleuProfond,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.2,
  );

  final String text;
  final String? sub;
  final bool sorted;
  final TextAlign align;

  const PalmaresHeaderLabel(
    this.text, {
    super.key,
    this.sub,
    this.sorted = false,
    this.align = TextAlign.center,
  });

  @override
  Widget build(BuildContext context) {
    final cross = align == TextAlign.start
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.center;
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: cross,
      children: [
        Text(
          text,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: align,
          style: titleStyle,
        ),
        if (sub != null)
          Text(
            sorted ? '$sub ▾' : sub!,
            maxLines: 1,
            textAlign: align,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textMuted,
            ),
          ),
      ],
    );
  }
}

/// Le nom d'un domaine au-dessus de ses branches : petites capitales terre
/// cuite (maquette).
class PalmaresPartLabel extends StatelessWidget {
  static final style = AppTypography.labelSmall.copyWith(
    color: AppColors.terreCuiteInk,
    fontWeight: FontWeight.w700,
    fontSize: AppTypography.labelSmall.fontSize! - 0.5,
    height: 1.15,
    letterSpacing: 0.2,
  );

  final String text;

  const PalmaresPartLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    maxLines: 3,
    overflow: TextOverflow.ellipsis,
    textAlign: TextAlign.center,
    style: style,
  );
}

/// La place, en texte : les trois premiers en terre cuite, « 2e ex » pour
/// un ex æquo, « NC » en gris pour un non classé.
class PalmaresPlaceBadge extends StatelessWidget {
  final PalmaresEleve eleve;

  const PalmaresPlaceBadge({super.key, required this.eleve});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final place = eleve.place;
    final ranked = !eleve.nonClasse && place != null;
    final podium = ranked && place <= 3;
    return Semantics(
      label: PalmaresFormat.place(l10n, eleve),
      excludeSemantics: true,
      child: Text(
        !ranked
            ? l10n.palmaresGridNotRankedShort
            : eleve.exAequo
            ? l10n.rplPlaceTiedShort(l10n.palmaresOrdinal(place))
            : l10n.palmaresOrdinal(place),
        maxLines: 1,
        style: AppTypography.labelLarge.copyWith(
          fontWeight: FontWeight.w700,
          color: !ranked
              ? AppColors.textMuted
              : podium
              ? AppColors.terreCuiteInk
              : AppColors.textSecondary,
        ),
      ),
    );
  }
}

/// L'élève : le nom complet en gras sur une ligne, « Fille » ou « Garçon »
/// dessous (tu au téléphone, où la colonne est resserrée).
class PalmaresStudentCell extends StatelessWidget {
  final PalmaresEleve eleve;
  final bool showSex;

  const PalmaresStudentCell({
    super.key,
    required this.eleve,
    this.showSex = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sex = showSex ? ClassResultsFormat.gender(l10n, eleve.genre) : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          PalmaresFormat.name(eleve),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.finance.copyWith(
            fontWeight: FontWeight.w600,
            color: eleve.nonClasse
                ? AppColors.textMuted
                : AppColors.textPrimary,
          ),
        ),
        if (sex != null && !eleve.nonClasse)
          Text(
            sex,
            maxLines: 1,
            style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
          ),
      ],
    );
  }
}
