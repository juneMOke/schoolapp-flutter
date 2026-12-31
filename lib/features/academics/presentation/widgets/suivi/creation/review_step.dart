import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/sujet_bareme.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/creation/evaluation_plan.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/creation_steps.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation_facts.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/popins/suivi_popin_parts.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/suivi_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Étape 4 : tout relire, puis annoncer ou garder en brouillon.
class ReviewStep extends StatelessWidget {
  final EvaluationPlan plan;

  const ReviewStep({super.key, required this.plan});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sujet = plan.sujet;
    final questions = sujet.questionValues;
    final bareme = sujet.bareme;
    final duree = sujet.dureeMinutes;
    final programme = plan.cadre.programme.isNotEmpty
        ? plan.cadre.programme
        : plan.chapterTitles;
    final muted = AppTypography.bodyMedium.copyWith(
      color: AppColors.textSecondary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        KubaPopinCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              CreationCardTitle(l10n.crsNwReviewAsk),
              FactGrid(
                facts: [
                  (
                    l10n.crsEvFactScale,
                    l10n.crsEvOutOf(
                      SuiviLabels.points(context, plan.maxPoints),
                    ),
                  ),
                  (l10n.crsEvFactWeight, '${plan.weight}'),
                  (
                    l10n.crsEvFactPeriod,
                    plan.period == null
                        ? '—'
                        : SuiviLabels.period(l10n, plan.period!),
                  ),
                  (
                    l10n.sujetDureeLabel,
                    duree == null
                        ? l10n.dureeUndefined
                        : SuiviLabels.duration(l10n, duree),
                  ),
                ],
              ),
            ],
          ),
        ),
        KubaPopinCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              PopinCardTitle(
                icon: Icons.event_outlined,
                title: l10n.crsNwReviewClasses,
              ),
              for (final c in plan.chosen)
                SuiviLead(
                  tile: CoursClassTile(
                    className: c.className,
                    toneIndex: c.toneIndex,
                  ),
                  title: SuiviLabels.date(context, plan.dateOf(c)!),
                  subtitle: l10n.crsEvCourseDate(
                    c.className,
                    l10n.crsNwReviewStudents(c.students),
                  ),
                ),
            ],
          ),
        ),
        KubaPopinCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [
              PopinCardTitle(
                icon: Icons.menu_book_outlined,
                title: l10n.crsEvFactProgramme,
              ),
              Text(
                programme.isEmpty
                    ? l10n.crsEvNoProgramme
                    : programme.join(', '),
                style: muted,
              ),
              const SizedBox(height: AppSpacing.xs),
              PopinCardTitle(
                icon: Icons.description_outlined,
                title: l10n.crsEvSubject,
                detail: questions.isEmpty
                    ? null
                    : l10n.crsEvQuestions(questions.length),
              ),
              if (questions.isEmpty)
                Text(l10n.crsNwReviewNoQuestion, style: muted)
              else if (bareme.status != BaremeStatus.complete)
                EteeloNotice.warning(
                  l10n.crsNwReviewGap(
                    SuiviLabels.points(context, bareme.total),
                    SuiviLabels.points(context, bareme.maxPoints),
                  ),
                ),
            ],
          ),
        ),
        if (!plan.isEditing)
          Text(
            '${l10n.crsNwReviewAnnounce} ${l10n.crsNwReviewDraft}',
            style: muted,
          ),
      ],
    );
  }
}
