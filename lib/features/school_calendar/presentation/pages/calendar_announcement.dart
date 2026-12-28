import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/communication/domain/entities/announcement_audience.dart';
import 'package:school_app_flutter/features/communication/domain/entities/announcement_content.dart';
import 'package:school_app_flutter/features/communication/presentation/bloc/pending_announcement_seed.dart';
import 'package:school_app_flutter/features/communication/presentation/helpers/communication_navigation.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope_options.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_labels.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/school_calendar_page_actions.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Prévenir les familles quand un calendrier publié change (arbitrage 8) : le
/// message de réussite propose un communiqué prérempli. Rien ne part d'ici :
/// l'école relit, puis envoie elle-même.
extension CalendarAnnouncementActions on SchoolCalendarPageActions {
  /// Un événement ajouté, modifié ou supprimé. Un brouillon n'est pas encore
  /// connu des familles ; les interrogations restent internes.
  void changed(
    String message,
    CalendarElement element, {
    bool deleted = false,
  }) {
    final state = cubit.state;
    final calendar = state.calendar;
    final known =
        calendar != null &&
        const {
          CalendarPhase.upcoming,
          CalendarPhase.inForce,
        }.contains(state.phaseOf(calendar));
    succeeded(
      message,
      known && element.nature != CalendarNature.assessment
          ? CalendarAnnouncement.event(
              context,
              element,
              state.scopes,
              deleted: deleted,
            )
          : null,
    );
  }

  /// [message], avec « Prévenir les familles » si [content] est proposé et
  /// que le compte peut envoyer un communiqué.
  void succeeded(String message, AnnouncementContent? content) {
    final l10n = AppLocalizations.of(context)!;
    final offered = content != null && rights.canAnnounce;
    AppSnackBar.showSuccess(
      context,
      message,
      actionLabel: offered ? l10n.agdYearNotifyFamilies : null,
      onAction: offered
          ? () {
              if (!context.mounted) return;
              GetIt.instance<PendingAnnouncementSeed>().request(content);
              openAnnouncements(context, title: l10n.subMenuAnnouncements);
            }
          : null,
    );
  }
}

/// Les communiqués proposés par le calendrier.
abstract final class CalendarAnnouncement {
  static AnnouncementContent published(
    BuildContext context,
    SchoolCalendar calendar,
  ) {
    final l10n = AppLocalizations.of(context)!;
    return AnnouncementContent(
      title: l10n.agdYearNoticeTitle(calendar.yearLabel),
      body: l10n.agdYearNoticePublished(
        calendar.yearLabel,
        CalendarLabels.weekdayWithYear(context, calendar.startDate),
        CalendarLabels.weekdayWithYear(context, calendar.endDate),
      ),
    );
  }

  static AnnouncementContent event(
    BuildContext context,
    CalendarElement element,
    CalendarScopeOptions scopes, {
    bool deleted = false,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final start = CalendarLabels.weekdayWithYear(context, element.startDate);
    final dates = element.startDate == element.endDate
        ? start
        : l10n.agdYearNoticeRange(
            start,
            CalendarLabels.weekdayWithYear(context, element.endDate),
          );
    final title = CalendarLabels.title(l10n, element);
    return AnnouncementContent(
      title: title,
      body: deleted
          ? l10n.agdYearNoticeDeleted(title, dates)
          : l10n.agdYearNoticeEvent(title, dates),
      audience: audience(element.scope, scopes),
    );
  }

  /// Les niveaux de l'école que [scope] concerne. Une portée que l'école ne
  /// sait pas traduire laisse la sélection vide : elle choisit elle-même,
  /// plutôt que d'écrire à toutes les familles.
  static AnnouncementAudience audience(
    CalendarScope scope,
    CalendarScopeOptions scopes,
  ) {
    if (scope is SchoolScope) return const SchoolAudience();
    final rhythms = {for (final c in scopes.cycles) c.code: c.rhythm};
    return LevelsAudience([
      for (final level in scopes.levels)
        if (level.id case final id?)
          if (ClassroomScopeKey(
            cycleCode: level.cycleCode,
            levelCode: level.code,
            rhythm: rhythms[level.cycleCode],
          ).isConcernedBy(scope))
            id,
    ]);
  }
}
