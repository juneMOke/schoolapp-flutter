import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/absent_popin.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/attendance/register/staff_row_actions.dart';

/// Les gestes de la file d'arrivée, en plus de ceux de la ligne : « Arrivé »,
/// « Absent » avec sa question, et « Retard » qui demande l'heure.
class RegisterGestures extends StaffRowActions {
  const RegisterGestures(super.context, super.row, {required super.frozen});

  StaffAttendanceCubit get _cubit => context.read<StaffAttendanceCubit>();

  /// Rend `false` si le geste est refusé avant d'écrire.
  Future<bool> arrive() async {
    if (intercept()) return false;
    await _cubit.perform(
      (c) => c.arrive(
        _cubit.state.snapshot,
        current,
        isToday: _cubit.state.isClockDay,
      ),
    );
    return true;
  }

  /// Rend `true` si l'absence est posée : la ligne glissée part, sinon elle
  /// revient.
  Future<bool> askAbsent() async {
    if (intercept()) return false;
    final choice = await showAbsentPopin(context, row);
    if (choice == null || !context.mounted) return false;
    await _cubit.perform(
      (c) => c.markAbsent(_cubit.state.snapshot, current, choice.justification),
    );
    return true;
  }

  /// La liste : « Retard » demande l'heure plutôt que d'en inventer une, et
  /// « Absent » pose la question de la file. Retoucher le statut l'efface.
  @override
  void choose(PresenceStatus status) {
    if (status == row.status) return super.choose(status);
    switch (status) {
      case PresenceStatus.late:
        unawaited(editArrival());
      case PresenceStatus.absent:
        unawaited(askAbsent());
      case PresenceStatus.present || PresenceStatus.none:
        super.choose(status);
    }
  }
}
