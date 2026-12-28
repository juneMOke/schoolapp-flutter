import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/status/sync_status_cubit.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_cubit.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_state.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_rights.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/school_calendar_list_actions.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/school_calendar_page_actions.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/school_calendar_publish_actions.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/calendars_list_actions.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/calendars_list_view.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La part « liste » de la page : les gestes de [CalendarsListView] branchés
/// sur le cubit, et la carte d'un brouillon supprimé qui sort avant que la
/// liste ne se relise.
class SchoolCalendarsList extends StatefulWidget {
  final SchoolCalendarState state;
  final SchoolCalendarCubit cubit;
  final CalendarRights rights;
  final bool online;

  const SchoolCalendarsList({
    super.key,
    required this.state,
    required this.cubit,
    required this.rights,
    required this.online,
  });

  @override
  State<SchoolCalendarsList> createState() => _SchoolCalendarsListState();
}

class _SchoolCalendarsListState extends State<SchoolCalendarsList> {
  String? _leavingId;

  SchoolCalendarCubit get _cubit => widget.cubit;

  SchoolCalendarListActions get _actions =>
      SchoolCalendarListActions(context, _cubit);

  Future<void> _delete(SchoolCalendar draft) async {
    if (!await _actions.confirmDelete(draft) || !mounted) return;
    setState(() => _leavingId = draft.id);
    await Future<void>.delayed(etDuration(context, AppMotion.rowLeave));
    await _cubit.load();
    if (!mounted) return;
    setState(() => _leavingId = null);
    AppSnackBar.showSuccess(
      context,
      AppLocalizations.of(context)!.agdCalDeleted(draft.yearLabel),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rights = widget.rights;
    final lastSync = context.select<SyncStatusCubit?, int?>(
      (c) => c?.state.lastSyncAtMs,
    );
    return CalendarsListView(
      state: widget.state,
      online: widget.online,
      // Un brouillon n'est servi qu'avec un droit d'écriture (K10).
      canSeeDrafts: rights.canSeeDrafts,
      canPublish: rights.canPublish,
      lastSync: lastSync == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(lastSync),
      leavingId: _leavingId,
      actions: CalendarsListActions(
        create: ({year}) => unawaited(_actions.create(year: year)),
        open: (c, {verifyOnly = false}) =>
            unawaited(_cubit.open(c.yearLabel, verifyOnly: verifyOnly)),
        openElement: (c, e) => unawaited(_actions.openElement(c, e)),
        duplicate: (c) => unawaited(_actions.duplicate(c)),
        publish: (c) => unawaited(
          SchoolCalendarPageActions(
            context,
            _cubit,
            rights,
          ).publish(online: widget.online, source: c),
        ),
        deleteDraft: (c) => unawaited(_delete(c)),
        retry: () => unawaited(_cubit.retry()),
        dismissOrphans: () => unawaited(_cubit.dismissOrphans()),
      ),
    );
  }
}
