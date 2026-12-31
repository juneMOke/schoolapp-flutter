import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_feedback.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/common/expense_overview_panel.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/dashboard/payroll_dashboard.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_dashboard_reading.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_dashboard_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_window.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que l'étape en cours ouvre ; `null` : ce compte n'y agit pas.
typedef PayrollStepAction = VoidCallback? Function(PayrollCircuitStep step);

/// « Où en est la paie » : quatre étapes, et le bouton de celle qui attend.
class PayrollCircuitPanel extends StatelessWidget {
  final PayrollDashboard dashboard;
  final PayrollDashboardCurrency section;
  final PayrollStepAction actionOf;

  const PayrollCircuitPanel({
    super.key,
    required this.dashboard,
    required this.section,
    required this.actionOf,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final steps = PayrollDashboardReading.steps(dashboard);
    final current = PayrollDashboardReading.currentStep(steps);
    final done = steps.where((state) => state.done).length;
    final narrow = PayrollWindow.isNarrow(context);
    final action = current == null ? null : actionOf(current);
    return ExpenseOverviewPanel(
      icon: Icons.checklist_rounded,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.finFeesDateSoft,
      title: l10n.payrollTbCircuitTitle,
      subtitle: current == null
          ? l10n.payrollTbCircuitDone(done)
          : l10n.payrollTbCircuitNext(
              done,
              PayrollDashboardLabels.step(l10n, current).toLowerCase(),
            ),
      action: action == null
          ? null
          : KubaButton(
              label: _actionLabel(l10n, current!),
              icon: PayrollDashboardLabels.stepIcon(current),
              tone: KubaButtonTone.secondary,
              onPressed: action,
            ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (index, state) in steps.indexed)
                Expanded(
                  child: _Step(
                    state: state,
                    first: index == 0,
                    last: index == steps.length - 1,
                    reached: done,
                    index: index,
                    current: state.step == current,
                    detail: _detail(context, l10n, state),
                    compact: narrow,
                  ),
                ),
            ],
          ),
          // Au téléphone, seule l'étape en cours dit où elle en est.
          if (narrow && current != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: ExcludeSemantics(
                child: Text(
                  _detail(
                    context,
                    l10n,
                    steps.firstWhere((state) => state.step == current),
                  ),
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.warningInk,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  static String _actionLabel(AppLocalizations l10n, PayrollCircuitStep step) =>
      switch (step) {
        PayrollCircuitStep.attendance => l10n.payrollTbOpenRecap,
        PayrollCircuitStep.prepared => l10n.payrollDashPrepare,
        PayrollCircuitStep.validated => l10n.payrollTbValidate,
        PayrollCircuitStep.paid => l10n.payrollTbRecordPayouts,
      };

  String _detail(
    BuildContext context,
    AppLocalizations l10n,
    PayrollStepState state,
  ) {
    final day = state.at == null ? null : PayrollLabels.day(context, state.at!);
    switch (state.step) {
      case PayrollCircuitStep.attendance:
        if (!state.done) return l10n.payrollTbAttendanceTodo;
        return day == null
            ? l10n.payrollTbAttendanceTaken
            : l10n.payrollTbClosedOn(day);
      case PayrollCircuitStep.prepared:
        if (!state.done) return l10n.payrollTbPreparedTodo;
        return day == null
            ? l10n.payrollTbPreparedDone
            : l10n.payrollTbSubmittedOn(day);
      case PayrollCircuitStep.validated:
        if (state.done) return day == null ? '' : l10n.payrollTbOn(day);
        final waiting = PayrollDashboardReading.awaitingApproval(
          dashboard,
          section.currency,
        );
        return waiting == 0
            ? l10n.payrollTbValidatedTodo
            : l10n.payrollTbAwaitingApproval(waiting);
      case PayrollCircuitStep.paid:
        if (state.done) return l10n.payrollTbAllPaid;
        final left = section.progress?.outstandingInCents ?? 0;
        if (!dashboard.isValidated) return l10n.payrollTbPaidTodo;
        return left == 0
            ? l10n.payrollTbLeftElsewhere
            : l10n.payrollTbLeftToPay(
                PayrollLabels.money(left, section.currency),
              );
    }
  }
}

class _Step extends StatelessWidget {
  final PayrollStepState state;
  final int index;
  final int reached;
  final bool first;
  final bool last;
  final bool current;
  final String detail;
  final bool compact;

  const _Step({
    required this.state,
    required this.index,
    required this.reached,
    required this.first,
    required this.last,
    required this.current,
    required this.detail,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final label = PayrollDashboardLabels.step(l10n, state.step);
    final ink = state.done
        ? AppColors.gestureOk
        : current
        ? AppColors.financeInk
        : AppColors.textMutedAa;
    return Semantics(
      container: true,
      label: [
        l10n.payrollTbStepA11y(
          index + 1,
          label,
          state.done
              ? l10n.payrollTbStepDone
              : current
              ? l10n.payrollTbStepCurrent
              : l10n.payrollTbStepTodo,
        ),
        if (detail.isNotEmpty) detail,
      ].join(', '),
      excludeSemantics: true,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _Link(visible: !first, filled: index <= reached),
              ),
              _dot(),
              Expanded(
                child: _Link(visible: !last, filled: index < reached),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style:
                  (compact
                          ? AppTypography.labelSmall
                          : AppTypography.labelLarge)
                      .copyWith(color: ink, fontWeight: FontWeight.w600),
            ),
          ),
          if (!compact && detail.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              child: Text(
                detail,
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall.copyWith(
                  color: current ? AppColors.warningInk : AppColors.textMutedAa,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _dot() => EtBump(
    trigger: state.done,
    duration: AppMotion.modeSwitch,
    child: Container(
      width: AppDimensions.hrPresRecapStepCircle,
      height: AppDimensions.hrPresRecapStepCircle,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: state.done
            ? AppColors.vertSavane
            : current
            ? AppColors.orDoux
            : AppColors.finFeesDateSoft,
      ),
      child: Icon(
        state.done
            ? Icons.check_rounded
            : PayrollDashboardLabels.stepIcon(state.step),
        size: AppSpacing.lg,
        color: state.done
            ? AppColors.textOnDark
            : current
            ? AppColors.financeInk
            : AppColors.textMutedAa,
      ),
    ),
  );
}

/// La moitié de trait d'un côté d'une étape ; il se remplit d'un cran par
/// étape faite.
class _Link extends StatelessWidget {
  final bool visible;
  final bool filled;

  const _Link({required this.visible, required this.filled});

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();
    return Container(
      height: AppDimensions.hrPresRecapStepLine,
      color: AppColors.finFeesDateSoft,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: filled ? 1 : 0),
        duration: etDuration(context, AppMotion.dashFigure),
        curve: AppMotion.outCurve,
        builder: (context, part, child) => FractionallySizedBox(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: part,
          child: child,
        ),
        child: const ColoredBox(color: AppColors.vertSavane),
      ),
    );
  }
}
