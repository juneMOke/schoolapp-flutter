import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_hover_lift.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/my_schools_dimensions.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_look.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_texts.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_tones.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/school_card_figures.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/school_card_header.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une école : qui elle est, où elle en est, et les deux gestes — sa fiche, ou
/// y entrer.
class SchoolCard extends StatelessWidget {
  final SchoolLook look;

  /// `null` tant que les chiffres ne sont pas là : on peut déjà entrer.
  final SchoolFigures? figures;
  final DateTime figuresDate;
  final bool isLastOpened;
  final bool isEntering;

  /// `null` = le geste n'est pas offert (ouverture en cours, fiche absente).
  final VoidCallback? onEnter;
  final VoidCallback? onSheet;

  /// Les boutons au bas de la hauteur imposée par la rangée.
  final bool fillHeight;

  const SchoolCard({
    super.key,
    required this.look,
    required this.figures,
    required this.figuresDate,
    this.isLastOpened = false,
    this.isEntering = false,
    this.fillHeight = false,
    required this.onEnter,
    required this.onSheet,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final figures = this.figures;
    final position = SchoolTexts.position(look.school, l10n);
    return EtHoverLift(
      borderRadius: AppRadius.brCard,
      lift: MySchoolsDimensions.cardHoverLift,
      builder: (context, hovered) => Semantics(
        container: true,
        explicitChildNodes: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surfaceRaised,
            borderRadius: AppRadius.brCard,
            border: Border.all(color: AppColors.border),
            boxShadow: AppElevation.shadowCard,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SchoolCardHeader(look: look, state: figures?.state),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (position != null || isLastOpened)
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.tight,
                        children: [
                          if (position != null)
                            _Tag(
                              icon: Icons.person_outline_rounded,
                              label: l10n.msYou(position),
                              ink: AppColors.schoolRoleInk,
                              fill: AppColors.schoolRoleSoft,
                            ),
                          if (isLastOpened)
                            _Tag(
                              icon: Icons.history_rounded,
                              label: l10n.msLastOpened,
                              ink: AppColors.bleuArdoise,
                              fill: AppColors.bleuArdoiseSoft,
                            ),
                        ],
                      ),
                    if (figures != null) ...[
                      const SizedBox(height: 14),
                      SchoolCardFigures(figures: figures, asOf: figuresDate),
                      const SizedBox(height: 14),
                      SchoolCardIssues(issues: figures.issues),
                    ],
                  ],
                ),
              ),
              if (fillHeight) const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
                child: _actions(context, l10n),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actions(BuildContext context, AppLocalizations l10n) {
    final height = pointerTarget(context, MySchoolsDimensions.cardButton);
    final name = look.school.name;
    return Row(
      children: [
        if (onSheet != null) ...[
          Expanded(
            flex: 3,
            child: Semantics(
              label: '${l10n.msSheet}, $name',
              button: true,
              excludeSemantics: true,
              onTap: onSheet,
              child: OutlinedButton.icon(
                onPressed: onSheet,
                style: OutlinedButton.styleFrom(
                  minimumSize: Size(0, height),
                  foregroundColor: AppColors.bleuProfond,
                  side: const BorderSide(
                    color: AppColors.finCollectFieldBorder,
                  ),
                  shape: const StadiumBorder(),
                  textStyle: AppTextStyles.action.copyWith(
                    fontFamily: AppTextStyles.moneyTabular.fontFamily,
                  ),
                ),
                icon: const Icon(Icons.visibility_outlined, size: 17),
                label: Text(l10n.msSheet),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        Expanded(
          flex: 4,
          child: Semantics(
            label: '${isEntering ? l10n.msEntering : l10n.msEnter}, $name',
            button: true,
            enabled: onEnter != null,
            excludeSemantics: true,
            onTap: onEnter,
            child: FilledButton(
              onPressed: onEnter,
              style: FilledButton.styleFrom(
                minimumSize: Size(0, height),
                backgroundColor: look.tint.solid,
                foregroundColor: AppColors.textOnDark,
                disabledBackgroundColor: isEntering
                    ? look.tint.solid
                    : AppColors.stateDisabled,
                disabledForegroundColor: AppColors.textOnDark,
                shape: const StadiumBorder(),
                textStyle: AppTextStyles.action.copyWith(
                  fontFamily: AppTextStyles.moneyTabular.fontFamily,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      isEntering ? l10n.msEntering : l10n.msEnter,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  if (isEntering)
                    const SizedBox.square(
                      dimension: 15,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.textOnDark,
                      ),
                    )
                  else
                    const Icon(Icons.arrow_forward_rounded, size: 17),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color ink;
  final Color fill;

  const _Tag({
    required this.icon,
    required this.label,
    required this.ink,
    required this.fill,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: fill, borderRadius: AppRadius.brPill),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: ink),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: ink,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// « 4 points à traiter », les deux premiers, et combien d'autres. Rien à
/// traiter se dit aussi : une case vide laisserait un doute.
class SchoolCardIssues extends StatelessWidget {
  static const int _shown = 2;

  final List<SchoolIssue> issues;

  const SchoolCardIssues({super.key, required this.issues});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = issues.isEmpty ? SchoolTone.good : SchoolTone.ofIssues(issues);
    final more = issues.length - _shown;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          tone.soft.withValues(alpha: 0.6),
          AppColors.surfaceRaised,
        ),
        borderRadius: AppRadius.brMd,
        border: Border.all(color: tone.fill.withValues(alpha: 0.28)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: tone.fill,
                    shape: BoxShape.circle,
                  ),
                  child: const SizedBox.square(dimension: 8),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    issues.isEmpty
                        ? l10n.msNothingTodo
                        : l10n.msTodo(issues.length),
                    style: AppTextStyles.action.copyWith(
                      fontSize: 13.5,
                      color: tone.ink,
                    ),
                  ),
                ),
              ],
            ),
            for (final issue in issues.take(_shown))
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(
                        SchoolTexts.issueIcon(issue.code),
                        size: 14,
                        color: AppColors.textMutedAa,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        SchoolTexts.issue(issue, l10n),
                        style: AppTextStyles.body.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          height: 1.35,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (more > 0)
              Padding(
                padding: const EdgeInsets.only(left: 21, top: 3),
                child: Text(
                  l10n.msMore(more),
                  style: AppTextStyles.body.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textMutedAa,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
