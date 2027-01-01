import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/buttons/primary_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_records.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_labels.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/calendars_notice_box.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/states/treasury_error_action.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'erreur de la liste, sous le bandeau : réseau, session, droit, serveur.
/// Un accès refusé ne propose jamais « Réessayer ».
class CalendarsListError extends StatelessWidget {
  final Failure failure;
  final VoidCallback onRetry;

  const CalendarsListError({
    super.key,
    required this.failure,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final type = EteeloErrorType.fromFailure(failure);
    final (title, message) = switch (type) {
      EteeloErrorType.network => (
        l10n.agdCalErrorNetworkTitle,
        l10n.agdCalErrorNetwork,
      ),
      EteeloErrorType.unauthorized => (
        l10n.schoolCalendarErrorUnauthorizedTitle,
        l10n.schoolCalendarError401,
      ),
      EteeloErrorType.forbidden => (
        l10n.schoolCalendarErrorForbiddenTitle,
        l10n.schoolCalendarError403,
      ),
      _ => (l10n.agdCalErrorServerTitle, l10n.agdCalErrorServer),
    };
    return EteeloErrorResult(
      type: type,
      title: title,
      message: message,
      messageMaxWidth: AppDimensions.agdCalErrorTextMax,
      primaryAction: treasuryErrorAction(
        context,
        type,
        onRetry: onRetry,
        prominent: true,
      ),
    );
  }
}

/// L'école n'a aucun calendrier : créer celui de l'année en cours.
class CalendarsEmpty extends StatelessWidget {
  final String year;

  /// `null` : pas le droit, ou hors ligne.
  final VoidCallback? onCreate;

  const CalendarsEmpty({super.key, required this.year, this.onCreate});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloEmptyResult(
      label: l10n.schoolCalendarEmptyTitle,
      description: l10n.schoolCalendarEmptyBody,
      medallionIcon: Icons.calendar_today_outlined,
      fullWidthCard: true,
      messageMaxWidth: AppDimensions.agdCalEmptyTextMax,
      primaryAction: onCreate == null
          ? null
          : PrimaryButton(
              label: l10n.schoolCalendarEmptyCreate(year),
              icon: Icons.add_rounded,
              fullWidth: false,
              onPressed: onCreate,
            ),
    );
  }
}

/// « Hors ligne. » : ce qui se voit, ce qui attend, et depuis quand.
class CalendarsOfflineNotice extends StatelessWidget {
  final DateTime? lastSync;

  const CalendarsOfflineNotice({super.key, this.lastSync});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sync = lastSync;
    return CalendarsNoticeBox(
      icon: Icons.cloud_off_outlined,
      title: l10n.agdCalOfflineTitle,
      body: [
        l10n.agdCalOfflineBody,
        if (sync != null)
          l10n.agdCalLastSync(
            CalendarLabels.dayWithYear(context, sync),
            MaterialLocalizations.of(context).formatTimeOfDay(
              TimeOfDay.fromDateTime(sync),
              alwaysUse24HourFormat: true,
            ),
          ),
      ].join(' '),
    );
  }
}

/// Les dates de l'année n'ont pas fini de descendre : les nombres affichés sont
/// incomplets.
class CalendarsPartialNotice extends StatelessWidget {
  final VoidCallback onRetry;

  const CalendarsPartialNotice({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return CalendarsNoticeBox(
      icon: Icons.sync_problem_outlined,
      title: l10n.agdCalPartialTitle,
      body: l10n.agdCalPartialBody,
      action: EteeloButton.ghost(
        label: l10n.syncIncompleteReadRetry,
        fullWidth: false,
        onPressed: onRetry,
      ),
    );
  }
}

/// Les ajouts refusés d'un brouillon supprimé ailleurs : ce qu'ils disaient,
/// jusqu'à ce que quelqu'un les écarte. Rien ne disparaît en silence.
class CalendarsOrphansNotice extends StatelessWidget {
  final List<SchoolEventRecord> records;
  final VoidCallback onDismiss;

  const CalendarsOrphansNotice({
    super.key,
    required this.records,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return CalendarsNoticeBox(
      icon: Icons.warning_amber_rounded,
      title: l10n.agdCalOrphansTitle(records.length),
      body: [
        for (final r in records)
          '• ${r.element.title} · ${CalendarLabels.dates(context, r.element)}',
        l10n.agdCalOrphansHint,
      ].join('\n'),
      action: EteeloButton.secondary(
        label: l10n.agdCalOrphansDismiss,
        size: EteeloButtonSize.regular,
        fullWidth: false,
        onPressed: onDismiss,
      ),
    );
  }
}

/// « Astuce : dupliquez … », et le geste.
class CalendarsDuplicateTip extends StatelessWidget {
  final String sourceYear;
  final String targetYear;
  final VoidCallback onDuplicate;

  const CalendarsDuplicateTip({
    super.key,
    required this.sourceYear,
    required this.targetYear,
    required this.onDuplicate,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          l10n.schoolCalendarTip(sourceYear),
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        EteeloButton.secondary(
          label: l10n.schoolCalendarDuplicateFor(targetYear),
          icon: Icons.copy_rounded,
          size: EteeloButtonSize.regular,
          fullWidth: false,
          onPressed: onDuplicate,
        ),
      ],
    );
  }
}
