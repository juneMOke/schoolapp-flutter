import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/export/sujet_copie_pdf.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/copie_options.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/sujet_question.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La feuille telle qu'elle s'imprimera, selon les choix en cours. Dessinée à
/// sa vraie taille, puis réduite à la place offerte.
class CopySheetPreview extends StatelessWidget {
  final SujetCopieContent content;
  final CopieOptions options;

  const CopySheetPreview({
    super.key,
    required this.content,
    required this.options,
  });

  static const _muted = TextStyle(color: AppColors.textSecondary);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      label: l10n.crsEdPreview,
      image: true,
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: MediaQuery.withNoTextScaling(
          child: Container(
            width: AppDimensions.crsCopySheet,
            constraints: const BoxConstraints(
              minHeight:
                  AppDimensions.crsCopySheet * AppDimensions.crsCopySheetRatio,
            ),
            padding: const EdgeInsets.all(AppSpacing.xxl),
            decoration: const BoxDecoration(
              color: AppColors.surfaceRaised,
              boxShadow: AppElevation.shadowPop,
            ),
            child: DefaultTextStyle(
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textPrimary,
              ),
              child: _sheet(context, l10n),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sheet(BuildContext context, AppLocalizations l10n) {
    final cadre = content.sujet.cadre;
    final max = SuiviLabels.points(context, content.maxPoints);
    final duree = cadre.dureeMinutes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.evalTitleWithSuffix(content.brancheNom, content.classroomName),
          style: AppTypography.labelMedium.copyWith(
            color: AppColors.terreCuite,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          content.titre,
          style: AppTypography.headlineMedium.copyWith(
            color: AppColors.bleuProfond,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          [
            content.dateLabel,
            if (options.duree && duree != null)
              l10n.copieSheetDuree(SuiviLabels.duration(l10n, duree)),
            l10n.copieSheetNotedOn(max),
          ].join('    '),
          style: _muted,
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: AppSpacing.md,
          children: [
            Text(l10n.copieSheetName, style: _muted),
            const Expanded(child: _AnswerLine()),
            Text(l10n.copieSheetGrade(max), style: _muted),
          ],
        ),
        const Divider(height: AppSpacing.xl, color: AppColors.border),
        if (options.programme && cadre.programme.isNotEmpty) ...[
          Text(l10n.sujetProgrammeLabel, style: AppTypography.labelLarge),
          for (final (i, line) in cadre.programme.indexed)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text('${i + 1}.  $line'),
            ),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (options.consignes)
          if (cadre.consignes case final consignes?) ...[
            Text(
              consignes,
              style: const TextStyle(fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        for (final (i, q) in content.sujet.questions.indexed)
          _question(context, l10n, i + 1, q),
      ],
    );
  }

  Widget _question(
    BuildContext context,
    AppLocalizations l10n,
    int number,
    SujetQuestion q,
  ) {
    final points = q.points;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.sm,
            children: [
              Text('$number.', style: AppTypography.labelLarge),
              Expanded(child: Text(q.enonce)),
              if (options.points && points != null)
                Text(
                  l10n.copieSheetQuestionPoints(
                    SuiviLabels.points(context, points),
                  ),
                  style: _muted,
                ),
            ],
          ),
          if (!options.reponses)
            for (var i = 0; i < 3; i++) const _AnswerLine()
          else if (q.reponseAttendue case final answer?)
            Container(
              margin: const EdgeInsets.only(top: AppSpacing.sm),
              padding: const EdgeInsets.all(AppSpacing.sm),
              color: AppColors.academicsAnswerSoft,
              child: Text(
                l10n.copieSheetCorrige(answer),
                style: const TextStyle(color: AppColors.academicsScoreGood),
              ),
            ),
        ],
      ),
    );
  }
}

class _AnswerLine extends StatelessWidget {
  const _AnswerLine();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.borderStrong)),
    ),
    child: SizedBox(height: AppDimensions.crsAnswerLine),
  );
}
