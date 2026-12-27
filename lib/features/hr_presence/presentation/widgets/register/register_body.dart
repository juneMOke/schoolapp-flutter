import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/controls/collection_view_mode.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/core/presence/presentation/widgets/presence_filter_empty.dart';
import 'package:school_app_flutter/core/presence/presentation/widgets/presence_warning.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/arrivals_view.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_filters.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_list.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_validated_bar.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_state.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/attendance/register/staff_register_actions.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/attendance/register/staff_register_empty.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le registre sous son bandeau : l'état du jour, les filtres, puis la file
/// d'arrivée ou la liste détaillée.
class RegisterBody extends StatelessWidget {
  final StaffAttendanceState state;
  final double width;
  final DateTime Function() now;

  const RegisterBody({
    super.key,
    required this.state,
    required this.width,
    this.now = DateTime.now,
  });

  @override
  Widget build(BuildContext context) => PermissionAware(builder: _build);

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<StaffAttendanceCubit>();
    final register = state.register;
    if (register.isEmpty) return const StaffRegisterEmpty();
    final lock = state.snapshot.dayLock(state.day);
    final monthClosed = state.snapshot.isMonthClosed(
      SchoolDayCalendar.monthOf(state.day),
    );
    final arrivals = state.viewMode == CollectionViewMode.grid;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        if (lock != null && lock.locked)
          RegisterValidatedBar(
            register: register,
            lock: lock,
            monthClosed: monthClosed,
          )
        else if (lock != null && lock.syncState == RecordSyncState.failed)
          PresenceWarning(
            icon: Icons.sync_problem,
            tone: PresenceStatus.absent,
            message: l10n.staffAttendanceValidationRefused,
          ),
        if (monthClosed)
          PresenceWarning(
            icon: Icons.lock_outline,
            tone: PresenceStatus.none,
            message: l10n.staffAttendanceMonthClosedBanner,
          ),
        RegisterFilters(state: state, width: width),
        if (_nothingShown(arrivals))
          PresenceFilterEmpty(
            label: l10n.staffAttendanceEmptyFilterTitle,
            allMarked:
                !arrivals && state.dayQuery.status == PresenceStatus.none,
            onShowAll: cubit.resetDayFilters,
          )
        else
          Opacity(
            opacity: register.frozen
                ? AppDimensions.presenceMarkFrozenOpacity
                : 1,
            child: arrivals
                ? ArrivalsView(state: state, width: width, now: now)
                : RegisterList(
                    register: register,
                    query: state.dayQuery,
                    width: width,
                    canEdit: StaffRegisterActions(context).canEditDay,
                  ),
          ),
      ],
    );
  }

  /// La file ignore le filtre de statut : elle est vide quand personne ne
  /// répond à la catégorie et à la recherche.
  bool _nothingShown(bool arrivals) => arrivals
      ? !state.register.all.any(state.dayQuery.withStatus(null).accepts)
      : state.register.isFilteredEmpty;
}
