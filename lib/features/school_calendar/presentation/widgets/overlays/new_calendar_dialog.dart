import 'dart:async';

import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/motion/et_resize.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/overlays/calendar_popin.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/overlays/new_calendar_check.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/overlays/new_calendar_steps.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une année qu'on peut créer, telle que le serveur la propose.
typedef NewCalendarYear = ({String yearLabel, FrameworkState framework});

/// Ce que l'appareil sait du cadre d'une année : sa rentrée et le nombre
/// d'éléments nationaux ; `null` s'il ne l'a pas.
typedef NewCalendarFacts = ({DateTime start, int national});

/// Nouveau calendrier, en deux étapes : choisir une année libre, vérifier,
/// puis créer le brouillon. Rend le calendrier créé.
class NewCalendarDialog extends StatefulWidget {
  final Future<Either<Failure, List<NewCalendarYear>>> Function() loadYears;
  final Future<Either<Failure, SchoolCalendar>> Function(String year) create;
  final NewCalendarFacts? Function(String year) factsOf;

  /// L'année choisie d'avance, si le serveur la propose.
  final String? initialYear;

  const NewCalendarDialog({
    super.key,
    required this.loadYears,
    required this.create,
    required this.factsOf,
    this.initialYear,
  });

  @override
  State<NewCalendarDialog> createState() => _NewCalendarDialogState();
}

class _NewCalendarDialogState extends State<NewCalendarDialog> {
  List<NewCalendarYear>? _years;
  NewCalendarYear? _year;
  bool _checking = false;
  bool _busy = false;
  Failure? _failure;
  SchoolCalendar? _created;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    if (_failure != null) setState(() => _failure = null);
    final result = await widget.loadYears();
    if (!mounted) return;
    setState(
      () => result.fold((f) => _failure = f, (years) {
        _years = years;
        _year =
            years.where((y) => y.yearLabel == widget.initialYear).firstOrNull ??
            years.firstOrNull;
      }),
    );
  }

  Future<void> _create() async {
    final year = _year;
    if (_busy || year == null) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    final result = await widget.create(year.yearLabel);
    if (!mounted) return;
    setState(() {
      _busy = false;
      result.fold((f) => _failure = f, (c) => _created = c);
    });
  }

  void _goTo({required bool checking}) => setState(() {
    _checking = checking;
    _failure = null;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final year = _year;
    final created = _created;
    final VoidCallback? next = year == null
        ? null
        : () => _goTo(checking: true);
    return CalendarPopin(
      eyebrow: l10n.agdCalNewStep(_checking ? 2 : 1),
      title: _checking ? l10n.agdCalNewCheck : l10n.agdCalNewChoose,
      maxWidth: AppDimensions.agdCalNewWidth,
      busy: _busy,
      error: switch (_failure) {
        final f? => calendarGestureFailure(l10n, f),
        null => null,
      },
      onSubmit: _checking ? _create : next,
      done: created == null
          ? null
          : EtConfirmOverlay(
              label: l10n.schoolCalendarSnackCreated(created.yearLabel),
              onDone: () => Navigator.of(context).pop(created),
            ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg - AppSpacing.xs / 2,
        children: [
          NewCalendarSteps(done: _checking ? 2 : 1),
          EtResize(
            duration: AppMotion.layout,
            child: EtStepSwitcher(
              stepKey: _checking,
              forward: _checking,
              child: _checking && year != null
                  ? NewCalendarCheck(
                      year: year,
                      facts: widget.factsOf(year.yearLabel),
                    )
                  : NewCalendarChoice(
                      years: _years,
                      failed: _years == null && _failure != null,
                      selected: year,
                      onSelect: (y) => setState(() => _year = y),
                    ),
            ),
          ),
        ],
      ),
      actions: _checking
          ? [
              EteeloButton.secondary(
                label: l10n.agdCalPreviousStep,
                icon: Icons.arrow_back_rounded,
                fullWidth: false,
                size: EteeloButtonSize.regular,
                onPressed: _busy ? null : () => _goTo(checking: false),
              ),
              EteeloButton.primary(
                label: l10n.schoolCalendarNewCreate,
                icon: Icons.add_rounded,
                fullWidth: false,
                size: EteeloButtonSize.regular,
                isLoading: _busy,
                onPressed: _busy ? null : _create,
              ),
            ]
          : [
              const CalendarPopinCancel(),
              if (_years == null && _failure != null)
                EteeloButton.primary(
                  label: l10n.treasuryRetry,
                  icon: Icons.refresh_rounded,
                  fullWidth: false,
                  size: EteeloButtonSize.regular,
                  onPressed: _load,
                )
              else
                EteeloButton.primary(
                  label: l10n.agdCalContinue,
                  icon: Icons.arrow_forward_rounded,
                  fullWidth: false,
                  size: EteeloButtonSize.regular,
                  onPressed: next,
                ),
            ],
    );
  }
}
