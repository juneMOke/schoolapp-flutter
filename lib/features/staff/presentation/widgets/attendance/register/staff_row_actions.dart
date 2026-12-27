import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_record.dart';
import 'package:school_app_flutter/core/presence/domain/clock_time.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_notice.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_command_outcome.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_labels.dart';
import 'package:school_app_flutter/core/presence/presentation/widgets/presence_popin.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_display_name.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_row_view.dart';
import 'package:school_app_flutter/core/presence/presentation/widgets/presence_time_dialog.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/attendance/justification/staff_justification_flow.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';

/// Les gestes sur l'agent d'une ligne du registre, **partagés** par la carte
/// de la grille et la ligne de la liste : ouvrir une modale, puis confier le
/// geste au cubit.
///
/// Un compte sans `hr.attendance.write`, ou un jour figé, intercepte tout,
/// avant même d'ouvrir une modale : l'écran dit pourquoi au lieu d'offrir une
/// saisie vouée au refus (en file d'envoi, elle attendrait un droit absent).
///
/// Chaque geste relit la ligne **au moment où il part** ([current]) : la ligne
/// affichée a pu changer entre-temps (double toucher, pull pendant une
/// modale), et partir de l'ancienne écraserait la plus récente.
class StaffRowActions implements PresenceRowActions {
  final BuildContext context;
  final StaffDayRow row;

  /// Le jour est-il figé (rapport validé, mois clos) ?
  final bool frozen;

  const StaffRowActions(this.context, this.row, {required this.frozen});

  /// Le compte détient-il `hr.attendance.write` ?
  bool get canWrite =>
      PermissionGate.allowsAccess(context, kStaffAttendanceWriteAccess);

  StaffAttendanceCubit get _cubit => context.read<StaffAttendanceCubit>();

  /// La ligne de cet agent dans l'état courant du cubit.
  @protected
  StaffDayRow get current {
    for (final fresh in _cubit.state.register.all) {
      if (fresh.member.id == row.member.id && fresh.day == row.day) {
        return fresh;
      }
    }
    return row;
  }

  /// Heures de départ proposées d'office.
  static final List<ClockTime> departureShortcuts = [
    ClockTime.fromMinutes(12 * 60 + 30),
    ClockTime.fromMinutes(14 * 60),
    ClockTime.fromMinutes(15 * 60 + 30),
  ];

  /// Dit pourquoi le geste est refusé ; `true` : ne rien ouvrir ni écrire.
  ///
  /// [justifying] : justifier un jour validé reste permis.
  @protected
  bool intercept({bool justifying = false}) {
    final kind = !canWrite
        ? StaffAttendanceNoticeKind.forbidden
        : frozen && !justifying
        ? StaffAttendanceNoticeKind.dayFrozen
        : null;
    if (kind == null) return false;
    _cubit.announce(StaffAttendanceNotice(kind));
    return true;
  }

  @override
  void cycle() {
    if (intercept()) return;
    unawaited(_cubit.perform((c) => c.cycle(_cubit.state.snapshot, current)));
  }

  @override
  void choose(PresenceStatus status) {
    if (intercept()) return;
    unawaited(
      _cubit.perform((c) => c.choose(_cubit.state.snapshot, current, status)),
    );
  }

  @override
  void clear() {
    if (intercept()) return;
    unawaited(_cubit.perform((c) => c.clear(_cubit.state.snapshot, current)));
  }

  @override
  void retry() {
    if (intercept()) return;
    unawaited(_cubit.perform((c) => c.retry(_cubit.state.snapshot, current)));
  }

  /// Une heure de plus ou de moins pour un vacataire à l'heure.
  void adjustHours(int deltaHours) {
    if (intercept()) return;
    unawaited(
      _cubit.perform((c) {
        final fresh = current;
        final worked = fresh.record?.workedMinutes ?? 0;
        return c.setWorked(
          _cubit.state.snapshot,
          fresh,
          worked + deltaHours * 60,
        );
      }),
    );
  }

  @override
  Future<void> editArrival() async {
    if (intercept()) return;
    final l10n = AppLocalizations.of(context)!;
    final settings = _cubit.state.snapshot.settings;
    final now = ClockTime.of(DateTime.now());
    final choice = await showKubaPopin<PresenceTimeChoice>(
      context,
      PresenceTimeDialog(
        title: l10n.presenceMarkTimeArrivalTitle(_name),
        popin: PresencePopinHead(
          overtitle:
              '$_name · ${PresenceLabels.longDay(MaterialLocalizations.of(context), row.day)}',
          title: l10n.staffAttendanceArrivalTitle,
        ),
        initial: row.record?.arrival,
        schedule: settings,
        shortcuts: PresenceTimeShortcut.arrivals(l10n, settings, now),
      ),
    );
    final time = choice?.time;
    if (time == null || !context.mounted) return;
    await _cubit.perform(
      (c) => c.setArrival(_cubit.state.snapshot, current, time),
    );
  }

  Future<void> editDeparture() async {
    if (intercept()) return;
    final l10n = AppLocalizations.of(context)!;
    final current = row.record?.departure;
    final choice = await showKubaPopin<PresenceTimeChoice>(
      context,
      PresenceTimeDialog(
        title: l10n.presenceMarkTimeDepartureTitle(_name),
        popin: PresencePopinHead(
          overtitle: [
            _name,
            if (row.record?.arrival case final arrival?)
              l10n.staffAttendanceArrivedAt(arrival.wire),
          ].join(' · '),
          title: l10n.hrPresRegDeparture,
        ),
        initial: current,
        canClear: current != null,
        shortcuts: [
          PresenceTimeShortcut(
            l10n.presenceMarkTimeNow,
            ClockTime.of(DateTime.now()),
          ),
          for (final time in departureShortcuts)
            PresenceTimeShortcut(time.wire, time),
        ],
      ),
    );
    if (choice == null || !context.mounted) return;
    await _cubit.perform(
      (c) => c.setDeparture(_cubit.state.snapshot, this.current, choice.time),
    );
  }

  @override
  Future<void> justify() async {
    if (intercept(justifying: true)) return;
    final closed = StaffCommandOutcome.closedToJustification(
      _cubit.state.snapshot,
      row.day,
    );
    if (closed != null) return _cubit.announce(closed);
    final StaffAttendanceRecord? record = current.record;
    if (record == null || !record.status.isIncident) return;
    final answer = await StaffJustificationFlow.ask(
      context,
      name: row.member.displayName,
      record: record,
    );
    if (answer == null || !context.mounted) return;
    var written = false;
    await _cubit.perform((c) async {
      final notice = await c.justify(
        _cubit.state.snapshot,
        current,
        answer.justification,
      );
      written = StaffJustificationFlow.accepted(notice);
      return notice;
    });
    if (written && context.mounted) await answer.settleAttachment(context);
  }

  String get _name => row.member.fullName;
}
