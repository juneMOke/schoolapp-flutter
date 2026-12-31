import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/type_evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/tracked_evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_publication.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/publication/publication_bloc.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/publication/publication_event.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/publication/publication_state.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/evaluations_state.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/publication_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/publication/publication_confirm.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Demande confirmation, puis publie un élément aux parents.
Future<void> publishToParents(
  BuildContext context,
  CourseEvaluation item,
  PublicationKind kind,
) async {
  final bloc = context.read<PublicationBloc>();
  final confirmed = await confirmPublication(
    context,
    kind: kind,
    effectif: item.eval.marks.expected,
    classroomName: item.course.className,
  );
  if (confirmed && !bloc.isClosed) {
    bloc.add(PublicationPublishRequested(item.eval.id, kind));
  }
}

/// Ce que les parents voient : l'annonce, les notes, le corrigé, le sujet.
class PublicationPanel extends StatelessWidget {
  final CourseEvaluation item;
  final DateTime today;
  final bool hasQuestions;

  /// Faux : le compte lit sans publier.
  final bool canPublish;

  /// Nul : le compte ne peut pas annoncer.
  final VoidCallback? onAnnounce;
  final VoidCallback? onEnterMarks;

  const PublicationPanel({
    super.key,
    required this.item,
    required this.today,
    required this.hasQuestions,
    required this.canPublish,
    required this.onAnnounce,
    required this.onEnterMarks,
  });

  TrackedEvaluation get _eval => item.eval;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ResultsPanel(
      icon: Icons.send_outlined,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.bleuArdoiseSoft,
      title: l10n.publicationSectionTitle,
      subtitle: l10n.crsEdPublishHint,
      child: BlocBuilder<PublicationBloc, PublicationState>(
        builder: (context, state) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, row) in [
              _announce(context, l10n),
              _marks(context, l10n, state),
              _answers(context, l10n, state),
              _subject(context, l10n, state),
            ].indexed) ...[
              if (i > 0) const Divider(height: 1, color: AppColors.border),
              row,
            ],
          ],
        ),
      ),
    );
  }

  Widget _announce(BuildContext context, AppLocalizations l10n) {
    final draft = _eval.isDraft;
    final on = _eval.annonceLe;
    return _Row(
      icon: Icons.campaign_outlined,
      title: l10n.crsEdAnnounceRow,
      done: !draft,
      status: draft
          ? l10n.crsEdNotVisible
          : on == null
          ? l10n.crsEdAnnounceDone
          : l10n.crsEdDoneOn(SuiviLabels.date(context, on.toLocal())),
      text: draft ? l10n.crsEdAnnounceDraft : l10n.crsEdAnnounceText,
      action: draft && onAnnounce != null
          ? _primary(l10n.crsNwAnnounce, onAnnounce)
          : null,
    );
  }

  Widget _marks(
    BuildContext context,
    AppLocalizations l10n,
    PublicationState state,
  ) {
    final published = state.context.publications.notes;
    final marks = _eval.marks;
    final pending = publicationPendingReason(l10n, state.context);
    final missing = marks.expected - marks.entered;
    return _Row(
      icon: Icons.edit_outlined,
      title: l10n.crsEdStepMarks,
      done: published != null,
      status: published == null
          ? l10n.crsEdNotVisible
          : l10n.crsEdPublishedOn(_day(context, published)),
      text: published != null
          ? l10n.crsEdMarksSeen
          : marks.expected == 0
          ? l10n.crsEdMarksNoStudent
          : missing > 0
          ? l10n.crsEdMarksMissing(missing)
          : pending ?? l10n.crsEdMarksReady,
      action: published != null
          ? null
          : marks.isComplete
          ? _publish(
              context,
              l10n,
              state,
              PublicationKind.notes,
              ready: pending == null,
            )
          : onEnterMarks != null && _eval.canGradeOn(today)
          ? KubaButton(
              label: l10n.crsEdEnterMarks,
              tone: KubaButtonTone.outline,
              squared: true,
              onPressed: onEnterMarks,
            )
          : null,
    );
  }

  Widget _answers(
    BuildContext context,
    AppLocalizations l10n,
    PublicationState state,
  ) {
    final blocked = !hasQuestions
        ? l10n.crsEdNeedsQuestion
        : !_eval.marks.isComplete
        ? l10n.crsEdAnswersWait
        : publicationPendingReason(l10n, state.context);
    return _sheet(
      context,
      l10n,
      state,
      kind: PublicationKind.corrige,
      icon: Icons.fact_check_outlined,
      title: l10n.crsEdAnswersRow,
      blocked: blocked,
      text: l10n.crsEdAnswersText,
    );
  }

  Widget _subject(
    BuildContext context,
    AppLocalizations l10n,
    PublicationState state,
  ) {
    final homework = _eval.type == TypeEvaluation.devoir;
    final blocked = !homework
        ? l10n.crsEdSubjectInClass(_eval.type.name)
        : !hasQuestions
        ? l10n.crsEdNeedsQuestion
        : _eval.isDraft
        ? l10n.crsEdSubjectNeedsAnnounce
        : publicationPendingReason(l10n, state.context);
    return _sheet(
      context,
      l10n,
      state,
      kind: PublicationKind.sujet,
      icon: homework ? Icons.description_outlined : Icons.lock_outline_rounded,
      title: l10n.crsEvSubject,
      blocked: blocked,
      text: l10n.crsEdSubjectText,
    );
  }

  /// Le corrigé ou le sujet : publié, il se retire.
  Widget _sheet(
    BuildContext context,
    AppLocalizations l10n,
    PublicationState state, {
    required PublicationKind kind,
    required IconData icon,
    required String title,
    required String? blocked,
    required String text,
  }) {
    final publications = state.context.publications;
    final etat = kind == PublicationKind.sujet
        ? publications.sujet
        : publications.corrige;
    return _Row(
      icon: icon,
      title: title,
      done: etat != null,
      status: etat == null
          ? l10n.crsEdNotVisible
          : l10n.crsEdPublishedOnOne(_day(context, etat)),
      text: etat == null ? blocked ?? text : text,
      action: etat == null
          ? blocked == null
                ? _publish(context, l10n, state, kind, ready: true)
                : null
          : canPublish
          ? KubaButton(
              label: l10n.publicationWithdraw,
              tone: KubaButtonTone.outline,
              squared: true,
              busy: state.inFlight == kind,
              onPressed: state.inFlight != null
                  ? null
                  : () => context.read<PublicationBloc>().add(
                      PublicationWithdrawRequested(_eval.id, kind),
                    ),
            )
          : null,
    );
  }

  Widget? _publish(
    BuildContext context,
    AppLocalizations l10n,
    PublicationState state,
    PublicationKind kind, {
    required bool ready,
  }) => canPublish
      ? _primary(
          l10n.publicationPublish,
          ready && state.inFlight == null
              ? () => publishToParents(context, item, kind)
              : null,
          busy: state.inFlight == kind,
        )
      : null;

  static Widget _primary(
    String label,
    VoidCallback? onPressed, {
    bool busy = false,
  }) =>
      KubaButton(label: label, squared: true, busy: busy, onPressed: onPressed);

  static String _day(BuildContext context, PublicationEtat etat) =>
      SuiviLabels.date(context, etat.publishedAt.toLocal());
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool done;
  final String status;
  final String text;
  final Widget? action;

  const _Row({
    required this.icon,
    required this.title,
    required this.done,
    required this.status,
    required this.text,
    required this.action,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
    child: LayoutBuilder(
      builder: (context, box) {
        final beside = box.maxWidth >= AppDimensions.crsCopySheetShown;
        final facts = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.md,
          children: [
            Container(
              width: AppDimensions.minTouchTarget,
              height: AppDimensions.minTouchTarget,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: done ? AppColors.crsDoneSoft : AppColors.bleuArdoiseSoft,
                borderRadius: AppRadius.brLg,
              ),
              child: Icon(
                done ? Icons.check_rounded : icon,
                color: done
                    ? AppColors.academicsScoreGood
                    : AppColors.bleuArdoise,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xs,
                children: [
                  Wrap(
                    spacing: AppSpacing.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(title, style: AppTypography.titleSmall),
                      Text(
                        status,
                        style: AppTypography.labelMedium.copyWith(
                          color: done
                              ? AppColors.academicsScoreGood
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    text,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (beside) ?action,
          ],
        );
        return beside || action == null
            ? facts
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.md,
                children: [facts, action!],
              );
      },
    ),
  );
}
