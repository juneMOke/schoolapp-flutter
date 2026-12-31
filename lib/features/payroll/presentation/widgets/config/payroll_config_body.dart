import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/results/results_sticky.dart';
import 'package:school_app_flutter/core/components/results/results_sticky_side.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/services/settings/payroll_settings_diff.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_deductions.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_inputs.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_menu.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_simulation.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/sections/payroll_config_arrears.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/sections/payroll_config_attendance.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/sections/payroll_config_history.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/sections/payroll_config_internal.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/sections/payroll_config_legal.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/sections/payroll_config_more.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/sections/payroll_config_payments.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les rubriques, le menu qui les suit au défilement, et la simulation : trois
/// colonnes quand la page est large, puces collées et simulation en bas sinon.
class PayrollConfigBody extends StatefulWidget {
  final PayrollConfigForm form;
  final PayrollSnapshot snapshot;
  final String month;

  const PayrollConfigBody({
    super.key,
    required this.form,
    required this.snapshot,
    required this.month,
  });

  @override
  State<PayrollConfigBody> createState() => PayrollConfigBodyState();
}

class PayrollConfigBodyState extends State<PayrollConfigBody> {
  final _keys = {
    for (final section in PayrollSettingsSection.values) section: GlobalKey(),
  };
  PayrollSettingsSection _current = PayrollSettingsSection.attendance;
  ScrollPosition? _position;
  bool _wide = false;

  /// Pendant qu'on va à une rubrique, celles qu'on traverse ne s'allument pas.
  bool _travelling = false;

  List<PayrollSettingsSection> get _sections => [
    for (final section in PayrollSettingsSection.values)
      if (switch (section) {
        PayrollSettingsSection.payments ||
        PayrollSettingsSection.arrears => widget.form.draft.showsPayments,
        PayrollSettingsSection.payslip =>
          widget.form.draft.showsPayments || widget.form.draft.showsWide,
        _ => true,
      })
        section,
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context)?.position;
    if (position == _position) return;
    _position?.removeListener(_follow);
    _position = position?..addListener(_follow);
  }

  @override
  void dispose() {
    _position?.removeListener(_follow);
    super.dispose();
  }

  /// Ce que les puces collées cachent en haut.
  double get _lead => _wide
      ? AppSpacing.lg
      : AppDimensions.minTouchTarget + 2 * AppSpacing.sm + AppSpacing.sm;

  double? _offsetOf(PayrollSettingsSection section) {
    final box = _keys[section]!.currentContext?.findRenderObject();
    if (box == null || !box.attached) return null;
    return RenderAbstractViewport.of(box).getOffsetToReveal(box, 0).offset;
  }

  void _follow() {
    final position = _position;
    if (!mounted || _travelling || position == null) return;
    final sections = _sections;
    var current = sections.first;
    if (position.pixels >= position.maxScrollExtent && position.pixels > 0) {
      current = _wide ? sections.last : _current;
    } else {
      for (final section in sections) {
        final offset = _offsetOf(section);
        if (offset == null) continue;
        if (offset - _lead <=
            position.pixels + AppDimensions.payrollCfgSpyLead) {
          current = section;
        }
      }
    }
    if (current != _current) setState(() => _current = current);
  }

  /// Va à [section] ; une tuile du bandeau passe aussi par ici.
  Future<void> go(PayrollSettingsSection section) async {
    final position = _position;
    final offset = _offsetOf(section);
    if (position == null || offset == null) return;
    setState(() => _current = section);
    final target = (offset - _lead).clamp(0.0, position.maxScrollExtent);
    if (!resultsMotion(context)) return position.jumpTo(target);
    _travelling = true;
    await position.animateTo(
      target,
      duration: AppMotion.pop,
      curve: AppMotion.outCurve,
    );
    _travelling = false;
  }

  Widget _section(PayrollSettingsSection section) => KeyedSubtree(
    key: _keys[section],
    child: switch (section) {
      PayrollSettingsSection.attendance => PayrollConfigAttendance(
        form: widget.form,
        month: widget.month,
      ),
      PayrollSettingsSection.ipr => PayrollConfigIpr(form: widget.form),
      PayrollSettingsSection.cnss => PayrollConfigCnss(form: widget.form),
      PayrollSettingsSection.internal => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          PayrollConfigInternal(form: widget.form),
          PayrollConfigDeductions(
            snapshot: widget.snapshot,
            readOnly: widget.form.readOnly,
          ),
        ],
      ),
      PayrollSettingsSection.payments => PayrollConfigPayments(
        form: widget.form,
      ),
      PayrollSettingsSection.arrears => PayrollConfigArrears(form: widget.form),
      PayrollSettingsSection.advances => PayrollConfigAdvances(
        form: widget.form,
      ),
      PayrollSettingsSection.payslip => PayrollConfigPayslip(form: widget.form),
      PayrollSettingsSection.history => PayrollConfigHistory(form: widget.form),
    },
  );

  Widget _menu({required bool chips}) => PayrollConfigMenu(
    chips: chips,
    sections: _sections,
    current: _current,
    countOf: widget.form.draft.countOf,
    onGo: (section) => unawaited(go(section)),
  );

  Widget _simulation(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [
      PayrollConfigSimulation(draft: widget.form.draft, month: widget.month),
      if (!widget.form.readOnly)
        TextButton(
          onPressed: widget.form.draft.resetToDefaults,
          style: TextButton.styleFrom(
            minimumSize: const Size(0, AppDimensions.minTouchTarget),
            foregroundColor: AppColors.textSecondary,
          ),
          child: Text(
            AppLocalizations.of(context)!.payrollCfgDefaultsAll,
            textAlign: TextAlign.center,
            style: const TextStyle(decoration: TextDecoration.underline),
          ),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      _wide = box.maxWidth >= AppDimensions.payrollCfgColumnsMin;
      final sections = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          for (final section in _sections) _section(section),
          if (!_wide) _simulation(context),
        ],
      );
      if (!_wide) {
        return ResultsStickyFrame(
          top: AppSpacing.sm,
          sticky: _menu(chips: true),
          builder: (context, slot) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.lg,
            children: [slot, sections],
          ),
        );
      }
      return ResultsStickySide(
        side: _menu(chips: false),
        sideWidth: AppDimensions.payrollCfgMenu,
        gap: AppSpacing.lg,
        top: AppSpacing.lg,
        child: ResultsStickySide(
          atEnd: true,
          side: _simulation(context),
          sideWidth: AppDimensions.payrollCfgSimulation,
          gap: AppSpacing.lg,
          top: AppSpacing.lg,
          child: sections,
        ),
      );
    },
  );
}
