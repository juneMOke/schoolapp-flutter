import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/presence/domain/clock_time.dart';
import 'package:school_app_flutter/core/presence/domain/presence_rules.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/common/hr_segments.dart';
import 'package:school_app_flutter/features/hr_presence/domain/register/arrivals_board.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/absents_panel.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/arrivals_timeline.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/to_mark_panel.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_state.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/attendance/register/staff_register_actions.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

enum _Tab { toMark, arrived, absent }

/// La file d'arrivée : à pointer d'un côté, la chronologie de l'autre. Deux
/// colonnes dès que la page reçoit de quoi lire les noms ; en dessous, trois
/// onglets.
class ArrivalsView extends StatefulWidget {
  final StaffAttendanceState state;
  final double width;

  /// L'heure de la tablette ; fixée par les tests.
  final DateTime Function() now;

  const ArrivalsView({
    super.key,
    required this.state,
    required this.width,
    this.now = DateTime.now,
  });

  @override
  State<ArrivalsView> createState() => _ArrivalsViewState();
}

class _ArrivalsViewState extends State<ArrivalsView> {
  _Tab _tab = _Tab.toMark;
  Timer? _minute;

  @override
  void initState() {
    super.initState();
    _arm();
  }

  @override
  void dispose() {
    _minute?.cancel();
    super.dispose();
  }

  /// À la minute suivante : passé la tolérance, « Arrivé » devient « en
  /// retard » sans qu'on touche l'écran.
  void _arm() {
    _minute = Timer(Duration(seconds: 60 - widget.now().second), () {
      if (!mounted) return;
      setState(() {});
      _arm();
    });
  }

  ArrivalNow get _arrivalNow {
    if (!widget.state.isClockDay) return ArrivalNow.past;
    final class_ = PresenceRules(
      widget.state.snapshot.settings,
    ).classify(ClockTime.of(widget.now()));
    return class_.status == PresenceStatus.late
        ? ArrivalNow.late
        : ArrivalNow.onTime;
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final register = state.register;
    final canEdit = StaffRegisterActions(context).canEditDay;
    final board = ArrivalsBoard.of(
      register,
      query: state.dayQuery,
      schedule: state.snapshot.settings,
    );
    final tabs = widget.width < AppBreakpoints.hrRegisterTwoColumnsMin;
    final toMark = ToMarkPanel(
      rows: board.toMark,
      register: register,
      now: _arrivalNow,
      compact: widget.width < AppBreakpoints.hrRegisterPhoneMax,
    );
    final arrived = ArrivalsTimeline(
      board: board,
      start: state.snapshot.settings.start,
      frozen: register.frozen,
      canEdit: canEdit,
    );
    final absents = AbsentsPanel(
      rows: board.absents,
      frozen: register.frozen,
      canEdit: canEdit,
    );
    if (!tabs) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 10, child: toMark),
          const SizedBox(width: AppSpacing.gridGap),
          Expanded(
            flex: 11,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                arrived,
                if (board.absents.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.gridGap),
                  absents,
                ],
              ],
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: _tabRail(context, board),
        ),
        const SizedBox(height: AppSpacing.sm),
        switch (_tab) {
          _Tab.toMark => toMark,
          _Tab.arrived => arrived,
          _Tab.absent => absents,
        },
        if (_tab == _Tab.toMark &&
            canEdit &&
            board.toMark.isNotEmpty &&
            widget.width < AppBreakpoints.hrRegisterPhoneMax) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            AppLocalizations.of(context)!.hrPresRegSwipeHint,
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textMutedAa,
            ),
          ),
        ],
      ],
    );
  }

  Widget _tabRail(BuildContext context, ArrivalsBoard board) {
    final l10n = AppLocalizations.of(context)!;
    HrSegment<_Tab> tab(_Tab value, String label, int count) => (
      value: value,
      label: l10n.hrPresRegTabCount(label, count),
      dot: null,
      count: null,
    );
    return HrSegments<_Tab>(
      semanticsLabel: l10n.hrPresRegStatusA11y,
      selected: _tab,
      onSelected: (value) => setState(() => _tab = value),
      options: [
        tab(_Tab.toMark, l10n.hrPresRegToMark, board.toMark.length),
        tab(_Tab.arrived, l10n.hrPresRegArrived, board.arrivedCount),
        tab(_Tab.absent, l10n.hrPresRegAbsents, board.absents.length),
      ],
    );
  }
}
