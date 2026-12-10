import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_mention.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/common/class_results_student_name.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_scope.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un groupe de la liste de proclamation (§4.11) : pastille de la couleur
/// de la mention, nom, effectif et seuil sur un filet de la couleur, puis
/// une ligne par élève — place, avatar, nom, %, décision.
class PalmaresMentionGroup extends StatelessWidget {
  final PalmaresMentionLines group;
  final int seuil;

  const PalmaresMentionGroup({
    super.key,
    required this.group,
    required this.seuil,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mention = group.mention;
    final ink = ResultsMentionLook.ink(mention);
    final from = PalmaresText.threshold(mention, seuil);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.only(bottom: AppDimensions.spacingXS),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: ink, width: AppDimensions.rtbDivider),
            ),
          ),
          child: Wrap(
            spacing: AppDimensions.spacingS,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                width: AppDimensions.spacingS + AppDimensions.spacingXS,
                height: AppDimensions.spacingS + AppDimensions.spacingXS,
                decoration: BoxDecoration(color: ink, shape: BoxShape.circle),
              ),
              Text(
                ResultsMentionLook.label(l10n, mention),
                style: AppTextStyles.sectionTitle.copyWith(color: ink),
              ),
              Text(
                '${group.lines.length}',
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                mention == null
                    ? l10n.rplMentionUnder(from)
                    : l10n.rplMentionFrom(from),
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        for (final line in group.lines) PalmaresLineRow(line: line),
      ],
    );
  }
}

/// Une ligne : place, élève, %, et la décision (colonne au-delà de 700, sous
/// le nom en deçà).
class PalmaresLineRow extends StatelessWidget {
  final PalmaresLine line;

  const PalmaresLineRow({super.key, required this.line});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final decision = line.decision;
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < AppBreakpoints.palmaresCompactMax;
        return ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppDimensions.spacingXS,
            ),
            child: Row(
              children: [
                SizedBox(
                  width: AppDimensions.rplPlaceColumn,
                  child: Text(
                    PalmaresText.place(l10n, line.place, line.exAequo),
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.bleuProfond,
                    ),
                  ),
                ),
                Expanded(
                  child: ClassResultsStudentName(
                    identity: line.eleve,
                    second: narrow && decision != null
                        ? PalmaresText.decision(l10n, decision)
                        : null,
                    secondColor: decision == null
                        ? null
                        : _decisionInk(decision),
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingS),
                Text(
                  PalmaresText.percent(l10n, line.pourcentage),
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: ResultsMentionLook.ink(line.mention),
                  ),
                ),
                if (!narrow && decision != null) ...[
                  const SizedBox(width: AppDimensions.spacingM),
                  _DecisionPill(decision: decision),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  static Color _decisionInk(PalmaresDecision d) =>
      d == PalmaresDecision.passe ? AppColors.rtbUpInk : AppColors.rtbDownInk;
}

class _DecisionPill extends StatelessWidget {
  final PalmaresDecision decision;

  const _DecisionPill({required this.decision});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pass = decision == PalmaresDecision.passe;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingS,
        vertical: AppDimensions.spacingXS,
      ),
      decoration: BoxDecoration(
        color: pass ? AppColors.rtbClosedSoft : AppColors.rtbDownSoft,
        borderRadius: BorderRadius.circular(AppDimensions.rtbChipRadius),
      ),
      child: Text(
        PalmaresText.decision(l10n, decision),
        style: AppTextStyles.caption.copyWith(
          fontWeight: FontWeight.w700,
          color: pass ? AppColors.rtbUpInk : AppColors.rtbDownInk,
        ),
      ),
    );
  }
}
