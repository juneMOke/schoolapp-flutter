import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_refusal.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_cubit.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_state.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_labels.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/calendar_announcement.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/calendar_family_notice.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/school_calendar_page_actions.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/overlays/publish_calendar_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Publier un calendrier (O5, CAL-R10).
extension SchoolCalendarPublishActions on SchoolCalendarPageActions {
  /// Un seul envoi, même sur un double appui (la fenêtre se ferme). Les
  /// événements hors du cadre se nomment avant l'envoi ; si le serveur en
  /// refuse d'autres ([refusedIds]), la fenêtre revient avec leurs noms.
  Future<void> publish({
    required bool online,
    SchoolCalendar? source,
    List<String> refusedIds = const [],
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final state = cubit.state;
    final opened = source ?? state.calendar;
    if (opened == null) return;
    // La version relue, si le calendrier a changé depuis la liste.
    final calendar =
        [
          for (final c in state.library.calendars)
            if (c.id == opened.id) c,
        ].firstOrNull ??
        opened;
    // La fenêtre suit l'état : un envoi qui finit la débloque sous les yeux.
    final ok = await PublishCalendarDialog.show(
      context,
      (_) => BlocBuilder<SchoolCalendarCubit, SchoolCalendarState>(
        bloc: cubit,
        builder: (_, now) =>
            _dialog(now, calendar, online: online, refusedIds: refusedIds),
      ),
    );
    if (!context.mounted || !ok) return;
    final result = await cubit.publish(
      source: source == null ? null : calendar,
    );
    if (!context.mounted) return;
    await result.fold(
      (failure) async {
        if (failure is CalendarRefusalFailure) {
          switch (failure.refusal) {
            // Sans rien à nommer sur l'appareil, le motif seul se lit.
            case CalendarRefusal.eventsOutOfYear
                when _outside(
                  cubit.state,
                  calendar,
                  failure.eventIds,
                ).isNotEmpty:
              return publish(
                online: online,
                source: source,
                refusedIds: failure.eventIds,
              );
            case CalendarRefusal.changed:
              return AppSnackBar.showError(context, l10n.agdYearPublishChanged);
            default:
              break;
          }
        }
        AppSnackBar.showError(context, CalendarLabels.failure(l10n, failure));
      },
      (published) async {
        succeeded(
          l10n.schoolCalendarSnackPublished(published.yearLabel),
          CalendarFamilyNotice.published(context, published),
        );
      },
    );
  }

  /// Les événements hors de l'année : ceux que l'appareil voit, et ceux que
  /// le serveur a nommés.
  Set<CalendarElement> _outside(
    SchoolCalendarState state,
    SchoolCalendar calendar,
    List<String> refusedIds,
  ) => {
    ...state.outOfYearOf(calendar),
    for (final r in state.recordsOf(calendar))
      if (refusedIds.contains(r.element.id)) r.element,
  };

  PublishCalendarDialog _dialog(
    SchoolCalendarState state,
    SchoolCalendar calendar, {
    required bool online,
    required List<String> refusedIds,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final summary = state.summaryOf(calendar);
    final outside = _outside(state, calendar, refusedIds);
    final current = state.inForce;
    return PublishCalendarDialog(
      relay: current == null || current.id == calendar.id
          ? null
          : (
              current: current.yearLabel,
              end: CalendarLabels.dayWithYear(context, current.endDate),
              start: CalendarLabels.dayWithYear(context, calendar.startDate),
            ),
      year: calendar.yearLabel,
      total: summary.shown.length,
      schoolCount: summary.schoolCount,
      toVerify: summary.toVerifyCount,
      hasFramework: calendar.hasFramework,
      online: online,
      pending: summary.pendingCount > 0,
      yearRange: CalendarLabels.yearRange(
        context,
        calendar.startDate,
        calendar.endDate,
      ),
      outOfYear: [
        for (final e in outside)
          l10n.agdYearOutOfYearItem(
            e.title,
            CalendarLabels.dates(context, e, year: true),
          ),
      ],
    );
  }
}
