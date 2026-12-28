import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_adaptive_sheet.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_records.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/calendar_summary.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_cubit.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/overlays/calendar_online_dialogs.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/overlays/calendar_popin.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/overlays/element_detail_sheet.dart';

/// Les gestes de la liste des calendriers : créer, dupliquer, supprimer un
/// brouillon, ouvrir un rendez-vous. L'envoi se fait dans la fenêtre ; le
/// brouillon créé s'ouvre quand elle se ferme.
class SchoolCalendarListActions {
  final BuildContext context;
  final SchoolCalendarCubit cubit;

  const SchoolCalendarListActions(this.context, this.cubit);

  Future<void> create({String? year}) async {
    final created = await CalendarPopin.show<SchoolCalendar>(
      context,
      NewCalendarDialog(
        initialYear: year,
        loadYears: cubit.creatableYears,
        create: (label) => cubit.create(label, openAfter: false),
        factsOf: _factsOf,
      ),
    );
    if (created != null) await cubit.open(created.yearLabel);
  }

  /// Vers l'année suivante, depuis un calendrier publié.
  Future<void> duplicate(SchoolCalendar source) async {
    final target = source.nextYearLabel;
    if (target == null || !source.isPublished) return;
    final state = cubit.state;
    final events = source.yearLabel == state.openYear
        ? state.events
        : state.libraryEvents[source.id] ?? const <SchoolEventRecord>[];
    int count(Iterable<CalendarNature> natures) => events
        .where((r) => !r.deleted && natures.contains(r.element.nature))
        .length;
    final created = await CalendarPopin.show<SchoolCalendar>(
      context,
      DuplicateCalendarDialog(
        sourceYear: source.yearLabel,
        targetYear: target,
        targetFramework: state.library.frameworkOf(target) == null
            ? FrameworkState.awaited
            : FrameworkState.integrated,
        sourceInForce: state.phaseOf(source) == CalendarPhase.inForce,
        eventCount: count(DuplicateCalendarDialog.eventNatures),
        windowCount: count(const [CalendarNature.assessment]),
        duplicate: (natures) =>
            cubit.duplicate(natures, source: source, openAfter: false),
        toVerifyOf: (c) => cubit.state.summaryOf(c).toVerifyCount,
      ),
    );
    if (created != null) await cubit.open(created.yearLabel);
  }

  /// Vrai quand le serveur a supprimé [draft].
  Future<bool> confirmDelete(SchoolCalendar draft) async {
    final summary = cubit.state.summaryOf(draft);
    final deleted = await CalendarPopin.show<bool>(
      context,
      DeleteDraftDialog(
        yearLabel: draft.yearLabel,
        eventCount: summary.schoolCount,
        pending: summary.pendingCount > 0,
        delete: () => cubit.deleteDraft(draft),
      ),
    );
    return deleted ?? false;
  }

  /// Le détail d'un rendez-vous, en lecture : on le modifie depuis son
  /// calendrier, que « Voir dans le calendrier » ouvre à sa date.
  Future<void> openElement(
    SchoolCalendar calendar,
    CalendarElement element,
  ) async {
    final state = cubit.state;
    final replaces = element.replaces;
    final choice = await showEteeloAdaptiveSheet<ElementDetailChoice>(
      context: context,
      maxWidth: AppDimensions.calendarDetailMaxWidth,
      builder: (_) => ElementDetailSheet(
        element: element,
        scopes: state.scopes,
        today: state.today,
        canEdit: false,
        showInCalendar: true,
        replaced: replaces == null
            ? null
            : state.library
                  .frameworkOf(calendar.yearLabel)
                  ?.items
                  .where((e) => e.id == replaces)
                  .firstOrNull,
      ),
    );
    if (choice != ElementDetailChoice.showInCalendar) return;
    await cubit.open(calendar.yearLabel, day: element.startDate);
  }

  NewCalendarFacts? _factsOf(String year) {
    final state = cubit.state;
    final framework = state.library.frameworkOf(year);
    if (framework == null) return null;
    final summary = CalendarSummary(
      elements: resolveCalendarElements(
        national: framework.items,
        events: const [],
        rhythm: state.effectiveRhythm,
      ),
    );
    return (start: framework.startDate, national: summary.nationalCount);
  }
}
