import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_adaptive_sheet.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/widgets/app_confirmation_dialog.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_cubit.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_labels.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_rights.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/calendar_announcement.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/calendar_single_gesture.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/school_calendar_replace_actions.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/overlays/element_detail_sheet.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/overlays/event_form_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les gestes de l'écran, de la sur-couche à l'accusé (CAL-I11 à I17).
class SchoolCalendarPageActions {
  final BuildContext context;
  final SchoolCalendarCubit cubit;
  final CalendarRights rights;

  const SchoolCalendarPageActions(this.context, this.cubit, this.rights);

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  /// O1, puis ce que l'utilisateur y choisit.
  Future<void> openElement(CalendarElement element) async {
    final choice = await showEteeloAdaptiveSheet<ElementDetailChoice>(
      context: context,
      maxWidth: AppDimensions.calendarDetailMaxWidth,
      builder: (_) => ElementDetailSheet(
        element: element,
        scopes: cubit.state.scopes,
        today: cubit.state.today,
        replaced: switch (element.replaces) {
          final id? => cubit.state.nationalOf(id),
          null => null,
        },
        // R13 : un calendrier archivé ne se touche plus, même depuis O1.
        canEdit:
            (element.isNational
                ? rights.canReplace(element.nature)
                : rights.canEdit(element.nature)) &&
            !(switch (cubit.state.calendar) {
              final c? => cubit.state.phaseOf(c).isReadOnly,
              null => true,
            }),
      ),
    );
    if (!context.mounted || choice == null) return;
    switch (choice) {
      case ElementDetailChoice.showInCalendar:
        // Offert depuis la liste seulement.
        break;
      case ElementDetailChoice.edit:
        await edit(element: element);
      case ElementDetailChoice.delete:
        await (element.isReplacement ? restore(element) : delete(element));
      case ElementDetailChoice.replace:
        await replace(element);
      case ElementDetailChoice.verify:
        final result = await cubit.verify(element);
        if (!context.mounted) return;
        result.fold(
          (f) =>
              AppSnackBar.showError(context, CalendarLabels.failure(_l10n, f)),
          (_) => AppSnackBar.showSuccess(
            context,
            _l10n.schoolCalendarSnackVerified,
          ),
        );
    }
  }

  /// O2, vide (à la date du jour touché) ou pré-rempli.
  Future<void> edit({CalendarElement? element, DateTime? day}) =>
      CalendarSingleGesture.run(cubit, () => _edit(element, day));

  Future<void> _edit(CalendarElement? element, DateTime? day) async {
    final state = cubit.state;
    final calendar = state.calendar;
    if (calendar == null) return;
    // Un remplacement suit le cadre : si l'élément national a changé de
    // nature ou de portée à une republication, la modification les reprend.
    final national = switch (element?.replaces) {
      final id? => state.nationalOf(id),
      null => null,
    };
    final initial = national == null
        ? element
        : element?.copyWith(nature: national.nature, scope: national.scope);
    final saved = await EventFormDialog.show(
      context,
      EventFormDialog(
        newId: cubit.newEventId(),
        yearLabel: calendar.yearLabel,
        initial: initial,
        // Le premier mois commence avant la rentrée, le dernier finit après.
        initialDay: day == null
            ? null
            : CalendarDays.clamp(day, calendar.startDate, calendar.endDate),
        natures: rights.writableNatures,
        scopes: state.scopes,
        yearStart: calendar.startDate,
        yearEnd: calendar.endDate,
        nationalElements: [
          for (final e in state.allElements)
            if (e.isNational || e.isReplacement) e,
        ],
      ),
    );
    if (!context.mounted || saved == null) return;
    final result = await cubit.saveEvent(saved, calendarId: calendar.id);
    if (!context.mounted) return;
    result.fold(
      (f) => AppSnackBar.showError(context, CalendarLabels.failure(_l10n, f)),
      (_) => changed(
        element == null
            ? _l10n.schoolCalendarSnackAdded(
                CalendarLabels.dates(context, saved, year: true),
              )
            : _l10n.schoolCalendarSnackEdited,
        calendar: calendar,
        told: [saved],
        saved: saved,
        before: element,
      ),
    );
  }

  /// O6, puis la suppression (CAL-R12).
  Future<void> delete(CalendarElement element) async {
    final calendar = cubit.state.calendar;
    if (calendar == null) return;
    final confirmed = await showAppConfirmationDialog(
      context: context,
      title: _l10n.schoolCalendarDeleteTitle,
      message: [
        _l10n.agdYearDeleteBody(
          element.title,
          CalendarLabels.dates(context, element, year: true),
          calendar.yearLabel,
        ),
        if (calendar.isPublished) _l10n.agdYearDeletePublished,
      ].join(' '),
      confirmLabel: _l10n.schoolCalendarDelete,
      cancelLabel: _l10n.schoolCalendarFormCancel,
      isDestructive: true,
    );
    if (!context.mounted || !confirmed) return;
    final result = await cubit.deleteEvent(element);
    if (!context.mounted) return;
    final removed = [element];
    result.fold(
      (f) => AppSnackBar.showError(context, CalendarLabels.failure(_l10n, f)),
      (_) => changed(
        _l10n.schoolCalendarSnackDeleted,
        calendar: calendar,
        told: removed,
        removed: removed,
      ),
    );
  }

  /// Un autre appareil a gagné : prévenir une fois (CAL-R16).
  Future<void> warnSuperseded() async {
    final superseded = await cubit.takeSuperseded();
    if (!context.mounted || superseded.isEmpty) return;
    AppSnackBar.showInfo(
      context,
      _l10n.schoolCalendarSupersededNotice(superseded.length),
    );
  }
}
