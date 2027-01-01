import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_filling.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_class_filling_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/filling/results_fill_students.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un enseignant à relancer, et ses cours incomplets.
typedef ResultsRecipient = ({String id, String name, List<String> courses});

/// La relance (R10) : le message, tel qu'il partira, et les enseignants des
/// cours incomplets. Le texte est fixe : l'opérateur n'accepte que lui.
class ResultsRemindView extends StatelessWidget {
  final ResultsClassFillingState state;

  const ResultsRemindView({super.key, required this.state});

  /// Seulement les enseignants des cours incomplets (A7).
  static List<ResultsRecipient> recipients(ResultsClassFilling value) {
    final byId = <String, ResultsRecipient>{};
    for (final c in value.byCourse) {
      final id = c.teacherId;
      if (c.isComplete || id == null) continue;
      byId
          .putIfAbsent(id, () => (id: id, name: c.teacher ?? '', courses: []))
          .courses
          .add(c.label);
    }
    return byId.values.toList()..sort((a, b) => a.name.compareTo(b.name));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final value = state.value!;
    if (state.remind == ResultsRemindStatus.sent) {
      return _Sent(reminder: state.reminder!, classe: value.classe.name);
    }
    final uncovered = value.byCourse
        .where((c) => !c.isComplete && c.teacherId == null)
        .length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: AppSpacing.lg,
                    color: AppColors.terreCuite,
                  ),
                  const SizedBox(width: AppSpacing.tight),
                  Text(
                    l10n.rdRemindMessage,
                    style: AppTypography.resultsBannerControl.copyWith(
                      color: AppColors.bleuProfond,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.tight),
              Text.rich(
                _emphasised(
                  l10n.rdRemindText(
                    value.stage.code ?? value.stage.label ?? '—',
                    value.classe.name,
                    ResultsUnitScope.of(context),
                  ),
                  strong: [?value.stage.code, value.classe.name],
                  italic: l10n.rdRemindYourCourses,
                ),
                style: AppTypography.finance.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w400,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        for (final (i, r) in recipients(value).indexed) ...[
          const SizedBox(height: AppDimensions.rdFriseGap),
          ResultsCascade(index: i + 1, child: _teacher(r)),
        ],
        if (uncovered > 0) ...[
          const SizedBox(height: AppDimensions.rdFriseGap),
          ResultsFillNote(text: l10n.rdRemindUncovered(uncovered)),
        ],
        if (state.remindFailure case final failure?) ...[
          const SizedBox(height: AppDimensions.rdFriseGap),
          Semantics(
            liveRegion: true,
            child: Text(
              _message(l10n, failure, ResultsUnitScope.of(context)),
              style: AppTypography.resultsBannerControl.copyWith(
                color: AppColors.rdLateInk,
              ),
            ),
          ),
        ],
      ],
    );
  }

  /// Ce qui change d'une relance à l'autre ressort dans la phrase.
  static TextSpan _emphasised(
    String text, {
    required List<String> strong,
    required String italic,
  }) {
    final marks = [...strong, italic];
    final spans = <TextSpan>[];
    text.splitMapJoin(
      RegExp(marks.map(RegExp.escape).join('|')),
      onMatch: (m) {
        final word = m[0]!;
        spans.add(
          TextSpan(
            text: word,
            style: word == italic
                ? const TextStyle(fontStyle: FontStyle.italic)
                : const TextStyle(fontWeight: FontWeight.w700),
          ),
        );
        return word;
      },
      onNonMatch: (t) {
        spans.add(TextSpan(text: t));
        return t;
      },
    );
    return TextSpan(children: spans);
  }

  static String _message(AppLocalizations l10n, Failure failure, String unit) {
    if (failure is NetworkFailure) return l10n.rdRemindOffline;
    final code = failure is ApiErrorDetails ? failure.detailCode : null;
    return switch (code) {
      'NOTHING_MISSING' => l10n.rdRemindNothing,
      // Un seul bulletin scellé ferme déjà la saisie de la classe.
      'STAGE_CLOSED' => l10n.rdRemindClosed(unit),
      'NO_TEACHER' => l10n.rdNoTeacher,
      'REMINDER_UNAVAILABLE' => l10n.rdRemindUnavailable,
      _ => l10n.rdRemindFailed,
    };
  }

  Widget _card({required Widget child}) => Container(
    padding: const EdgeInsets.all(AppDimensions.rdTilePad),
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: AppRadius.brMd,
      border: Border.all(color: AppColors.rdNeutralCell),
    ),
    child: child,
  );

  Widget _teacher(ResultsRecipient r) => _card(
    child: Row(
      children: [
        PersonAvatar(
          firstName: r.name.split(' ').last,
          lastName: r.name.split(' ').first,
          personId: r.id,
          size: AppDimensions.rdRowEye,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                r.name,
                style: AppTypography.titleSmall.copyWith(
                  color: AppColors.bleuProfond,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                r.courses.join(' · '),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// La coche, et ce que l'opérateur a accepté — pas « reçu ».
class _Sent extends StatelessWidget {
  final ResultsReminder reminder;
  final String classe;

  const _Sent({required this.reminder, required this.classe});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sent = reminder.countOf(ResultsReminderStatus.sent);
    final already = reminder.countOf(ResultsReminderStatus.alreadySent);
    final without = reminder.countOf(ResultsReminderStatus.noNumber);
    final color = sent > 0 ? AppColors.rdReady : AppColors.rdAlmost;
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
        child: Column(
          children: [
            ResultsPop(
              child: Icon(
                sent > 0
                    ? Icons.check_circle_rounded
                    : Icons.info_outline_rounded,
                size: AppDimensions.rdRingClass / 2,
                color: color,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              sent > 0 ? l10n.rdRemindSent : l10n.rdRemindNone,
              style: AppTypography.rdSerif.copyWith(
                color: AppColors.bleuProfond,
              ),
            ),
            for (final line in [
              if (sent > 0) l10n.rdRemindSentTo(sent, classe),
              if (already > 0) l10n.rdRemindAlready(already),
              if (without > 0) l10n.rdRemindNoNumber(without),
            ])
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  line,
                  textAlign: TextAlign.center,
                  style: AppTypography.finance.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
