import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_document_viewer.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/school/presentation/cubit/school_identity_cubit.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_cubit.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_state.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/export/school_calendar_pdf.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_labels.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_weekday_labels.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/calendar_single_gesture.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// O7 — imprimer le calendrier (CAL-R17), composé sur l'appareil (K14) : la
/// même page en ligne et hors ligne. Un brouillon s'imprime avec la mention
/// « Brouillon ».
Future<void> printSchoolCalendar(
  BuildContext context,
  SchoolCalendarCubit cubit,
) => CalendarSingleGesture.run(cubit, () => _print(context, cubit.state));

/// Les textes de la page, pris à l'écran.
SchoolCalendarPdfLabels schoolCalendarPdfLabels(
  BuildContext context,
  SchoolCalendarState state,
  SchoolCalendar calendar,
) {
  final draft = !calendar.isPublished;
  final l10n = AppLocalizations.of(context)!;
  final dates = MaterialLocalizations.of(context);
  final published = calendar.publishedAt;
  final school = context.read<SchoolIdentityCubit?>()?.state.school?.name ?? '';
  return SchoolCalendarPdfLabels(
    schoolName: school,
    title: l10n.schoolCalendarPdfTitle(calendar.yearLabel),
    range: CalendarLabels.yearRange(
      context,
      calendar.startDate,
      calendar.endDate,
    ),
    draftStamp: draft ? l10n.agdYearPdfDraftStamp : null,
    publishedOn: draft
        ? l10n.agdYearPdfDraft
        : published == null
        ? ''
        : l10n.schoolCalendarPdfPublished(dates.formatMediumDate(published)),
    keyDatesTitle: l10n.schoolCalendarPdfKeyDates,
    nationalNote: l10n.schoolCalendarPdfNationalNote,
    printedOn: l10n.schoolCalendarPdfPrinted(
      dates.formatMediumDate(SchoolTime.today(DateTime.now())),
    ),
    brand: 'ETEELO CONNECT',
    weekdayInitials: CalendarWeekdayLabels.of(context, compact: true),
    monthName: (month) => CalendarLabels.month(context, month),
    natureName: (n) => CalendarLabels.natureShort(l10n, n),
    dates: (e) => CalendarLabels.dates(context, e),
    elementTitle: (e) => CalendarLabels.title(l10n, e),
    scopeName: (e) => e.scope is SchoolScope
        ? null
        : CalendarLabels.scope(l10n, e.scope, state.scopes),
  );
}

/// Ce qui s'imprime : ce que l'écran compte, sans les ajouts que le serveur a
/// refusés (l'écran les marque, une page affichée au mur ne le peut pas).
List<CalendarElement> printedElements(
  SchoolCalendarState state,
  SchoolCalendar calendar,
) {
  final refused = {
    for (final r in state.recordsOf(calendar))
      if (r.isRejectedCreation) r.element.id,
  };
  return [
    for (final e in state.summaryOf(calendar).shown)
      if (!refused.contains(e.id)) e,
  ];
}

Future<void> _print(BuildContext context, SchoolCalendarState state) async {
  final calendar = state.calendar;
  if (calendar == null) return;
  final l10n = AppLocalizations.of(context)!;
  final labels = schoolCalendarPdfLabels(context, state, calendar);
  try {
    final bytes = await SchoolCalendarPdf.build(
      startDate: calendar.startDate,
      endDate: calendar.endDate,
      elements: printedElements(state, calendar),
      labels: labels,
    );
    if (!context.mounted) return;
    await showEteeloDocumentViewer(
      context,
      title: l10n.schoolCalendarPrintTitle,
      eyebrow: calendar.isPublished
          ? l10n.schoolCalendarPrintEyebrow(calendar.yearLabel)
          : l10n.agdYearPrintDraftEyebrow(calendar.yearLabel),
      description: l10n.schoolCalendarPrintIntro,
      document: PrintableDocument(
        bytes: bytes,
        fileName: SchoolCalendarPdf.fileName(calendar.yearLabel),
      ),
    );
  } catch (_) {
    if (context.mounted) {
      AppSnackBar.showError(context, l10n.schoolCalendarPrintFailed);
    }
  }
}

/// Le document officiel du ministère (contrat du 2026-11-20) : servi tel quel
/// par le serveur, sans numéro ni scellé, ouvert dans la visionneuse.
Future<void> openFrameworkDocument(
  BuildContext context,
  SchoolCalendarCubit cubit,
) => CalendarSingleGesture.run(cubit, () => _openDocument(context, cubit));

Future<void> _openDocument(
  BuildContext context,
  SchoolCalendarCubit cubit,
) async {
  final year = cubit.state.calendar?.yearLabel;
  if (year == null) return;
  final l10n = AppLocalizations.of(context)!;
  final result = await cubit.frameworkDocument();
  if (!context.mounted) return;
  await result.fold(
    (_) async => AppSnackBar.showError(
      context,
      l10n.schoolCalendarOfficialDocumentFailed,
      retryLabel: l10n.treasuryRetry,
      onRetry: () {
        if (context.mounted) openFrameworkDocument(context, cubit);
      },
      duration: AppSnackBar.offerDuration,
      persist: false,
    ),
    (document) => showEteeloDocumentViewer(
      context,
      title: l10n.schoolCalendarOfficialDocumentTitle(year),
      document: document,
    ),
  );
}
