import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/screen_back_scope.dart';
import 'package:school_app_flutter/core/offline/online_only.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_cubit.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_state.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_rights.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/calendar_location.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/school_calendar_page_actions.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/school_calendar_print.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/school_calendar_publish_actions.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/calendar/calendar_actions_row.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/calendar/calendar_detail_skeleton.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/calendar/calendar_detail_view.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/calendars_list_header.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/calendars_list_skeleton.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/calendars_list_view.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/states/school_calendar_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Agenda & Horaires ▸ Calendrier scolaire : la liste des calendriers, puis
/// un calendrier en trois vues. L'adresse retient l'année ouverte, la vue, le
/// mois, le jour touché, les natures masquées, la source, « à vérifier » et le
/// rythme (A19 de la spec).
class SchoolCalendarPage extends StatelessWidget {
  const SchoolCalendarPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => GetIt.instance<SchoolCalendarCubit>()..load(pull: true),
    child: OnlineOnly(builder: (context, online) => _Screen(online: online)),
  );
}

class _Screen extends StatelessWidget {
  final bool online;

  const _Screen({required this.online});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SchoolCalendarCubit>();
    // Un envoi accusé SUPERSEDED : prévenir une fois (CAL-R16).
    return BlocConsumer<SchoolCalendarCubit, SchoolCalendarState>(
      listenWhen: (a, b) =>
          a.events != b.events || a.calendar?.id != b.calendar?.id,
      listener: (context, state) {
        final rights = CalendarRights.of(context);
        if (_isHidden(state, rights)) return cubit.closeCalendar();
        unawaited(
          SchoolCalendarPageActions(context, cubit, rights).warnSuperseded(),
        );
      },
      builder: (context, state) => CalendarLocation(
        state: state,
        cubit: cubit,
        // Le retour ferme le calendrier avant de quitter l'écran.
        child: ScreenBackScope(
          canPop: state.openYear == null,
          onBack: cubit.closeCalendar,
          child: _shortcuts(
            context,
            state,
            cubit,
            AppPageBackground(
              width: PageContentWidth.wide,
              child: _content(context, state, cubit),
            ),
          ),
        ),
      ),
    );
  }

  /// Un brouillon ouvert par l'adresse sans droit d'écriture : la base locale
  /// d'une tablette partagée peut le contenir. L'année est introuvable.
  static bool _isHidden(SchoolCalendarState state, CalendarRights rights) =>
      state.calendar?.isPublished == false && !rights.canSeeDrafts;

  /// CAL-I20 au poste : F5 relit, Ctrl+N ajoute (un calendrier dans la
  /// liste, un événement dans un calendrier ouvert), Ctrl+P imprime.
  Widget _shortcuts(
    BuildContext context,
    SchoolCalendarState state,
    SchoolCalendarCubit cubit,
    Widget child,
  ) {
    final rights = CalendarRights.of(context);
    final actions = SchoolCalendarPageActions(context, cubit, rights);
    final calendar = _isHidden(state, rights) ? null : state.calendar;
    final VoidCallback? create = switch (calendar) {
      null when rights.canPublish && online => () => unawaited(
        actions.create(),
      ),
      final c? when rights.canWrite && !state.phaseOf(c).isReadOnly =>
        () => unawaited(actions.edit(day: state.selectedDay)),
      _ => null,
    };
    return PageActionShortcut(
      action: PageAction.refresh,
      onInvoke: () => unawaited(cubit.load(pull: true)),
      child: PageActionShortcut(
        action: PageAction.create,
        onInvoke: create,
        child: PageActionShortcut(
          action: PageAction.print,
          onInvoke: calendar != null
              ? () => unawaited(printSchoolCalendar(context, state))
              : null,
          child: child,
        ),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    SchoolCalendarState state,
    SchoolCalendarCubit cubit,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final rights = CalendarRights.of(context);
    final actions = SchoolCalendarPageActions(context, cubit, rights);
    final canCreate = rights.canPublish && online;
    // La liste garde son en-tête pendant le chargement et l'erreur (§5).
    Widget withHeader(Widget body) => state.openYear != null
        ? body
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CalendarsListHeader(
                onCreate: canCreate ? () => unawaited(actions.create()) : null,
              ),
              const SizedBox(height: AppSpacing.lg),
              body,
            ],
          );
    switch (state.status) {
      case SchoolCalendarStatus.loading:
        return withHeader(
          state.openYear != null
              ? CalendarDetailSkeleton(
                  semanticsLabel: l10n.schoolCalendarLoading,
                )
              : CalendarsListSkeleton(
                  semanticsLabel: l10n.schoolCalendarLoading,
                ),
        );
      case SchoolCalendarStatus.failure:
        return withHeader(
          SchoolCalendarErrorState(
            failure: state.failure ?? const StorageFailure(),
            onRetry: () => unawaited(cubit.load(pull: true)),
          ),
        );
      case SchoolCalendarStatus.ready:
        final calendar = _isHidden(state, rights) ? null : state.calendar;
        if (calendar == null) {
          return CalendarsListView(
            state: state,
            canCreate: canCreate,
            canDuplicate: canCreate,
            online: online,
            onCreate: () => unawaited(actions.create()),
            onOpen: (year) => unawaited(cubit.open(year)),
            onDuplicate: (c) => unawaited(actions.duplicate(source: c)),
            // Un brouillon n'est servi qu'avec un droit d'écriture (K10).
            canSeeDrafts: rights.canSeeDrafts,
            canPublish: canCreate,
            onPublish: (c) =>
                unawaited(actions.publish(online: online, source: c)),
          );
        }
        final phase = state.phaseOf(calendar);
        final next = calendar.nextYearLabel;
        final nextFree =
            next != null &&
            state.library.calendars.every((c) => c.yearLabel != next);
        return CalendarDetailView(
          state: state,
          cubit: cubit,
          calendar: calendar,
          rights: rights,
          online: online,
          actions: CalendarActions(
            back: cubit.closeCalendar,
            openElement: (e) => unawaited(actions.openElement(e)),
            addOn: (day) => unawaited(actions.edit(day: day)),
            // Seul un calendrier publié se duplique (contrat).
            duplicate:
                calendar.isPublished && rights.canPublish && online && nextFree
                ? () => unawaited(actions.duplicate())
                : null,
            print: () => unawaited(printSchoolCalendar(context, state)),
            officialDocument:
                online &&
                    state.library.frameworkOf(calendar.yearLabel)?.document !=
                        null
                ? () => unawaited(openFrameworkDocument(context, cubit))
                : null,
            publishEnabled: online,
            publish: rights.canPublish && phase == CalendarPhase.draft
                ? () => unawaited(actions.publish(online: online))
                : null,
          ),
        );
    }
  }
}
