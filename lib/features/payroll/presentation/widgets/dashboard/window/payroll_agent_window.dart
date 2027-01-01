import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/dashboard/payroll_dashboard.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/dashboard/payroll_dashboard_agents_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/window/payroll_agent_window_body.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/window/payroll_agent_window_foot.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/window/payroll_agent_window_head.dart';

/// Ce que la fenêtre d'un bulletin reçoit de la liste d'où elle s'ouvre : ses
/// lignes, filtrées comme elle, que « Précédent » et « Suivant » parcourent.
class PayrollAgentWindowRequest {
  final PayrollDashboard dashboard;
  final PayrollDashboardCurrency section;
  final String staffMemberId;

  /// Les mois du graphique, du plus ancien au plus récent.
  final List<String> months;
  final ValueChanged<PayrollDashboardRow> onDetail;

  const PayrollAgentWindowRequest({
    required this.dashboard,
    required this.section,
    required this.staffMemberId,
    required this.months,
    required this.onDetail,
  });
}

/// Ouvre le bulletin du mois d'un agent (R13).
Future<void> showPayrollAgentWindow(
  BuildContext context,
  PayrollAgentWindowRequest request,
) => etShowPopin<void>(
  context,
  (_) => BlocProvider.value(
    value: context.read<PayrollDashboardAgentsCubit>(),
    child: PayrollAgentWindow(request: request),
  ),
  blurred: true,
  overShell: true,
);

/// La fenêtre : ← → d'un agent à l'autre, Échap ferme.
class PayrollAgentWindow extends StatefulWidget {
  final PayrollAgentWindowRequest request;

  const PayrollAgentWindow({super.key, required this.request});

  @override
  State<PayrollAgentWindow> createState() => _PayrollAgentWindowState();
}

class _PayrollAgentWindowState extends State<PayrollAgentWindow> {
  late int _index = widget.request.section.rows
      .indexWhere((row) => row.staffMemberId == widget.request.staffMemberId)
      .clamp(0, widget.request.section.rows.length - 1);
  bool _forward = true;

  List<PayrollDashboardRow> get _rows => widget.request.section.rows;

  void _step(int direction) {
    final next = _index + direction;
    if (next < 0 || next >= _rows.length) return;
    setState(() {
      _forward = direction > 0;
      _index = next;
    });
  }

  void _detail() {
    final row = _rows[_index];
    Navigator.of(context).pop();
    widget.request.onDetail(row);
  }

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _step(-1),
      const SingleActivator(LogicalKeyboardKey.arrowRight): () => _step(1),
      const SingleActivator(LogicalKeyboardKey.escape): () =>
          unawaited(Navigator.of(context).maybePop()),
    },
    child: Focus(
      autofocus: true,
      child: DashboardMotionScope(
        motion: DashboardMotion.v21,
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          child: _frame(context),
        ),
      ),
    ),
  );

  Widget _frame(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final sheet = size.width < AppBreakpoints.detailCompactMax;
    const radius = Radius.circular(AppDimensions.rtbPanelRadius);
    final shape = sheet
        ? const BorderRadius.vertical(top: radius)
        : const BorderRadius.all(radius);
    return SafeArea(
      bottom: false,
      child: Align(
        alignment: sheet ? Alignment.bottomCenter : Alignment.center,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: sheet ? double.infinity : AppDimensions.payrollTbWindow,
            maxHeight: size.height * AppDimensions.finCollectPopinMaxPart,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: shape,
              boxShadow: AppElevation.shadowPop,
            ),
            child: Material(
              color: AppColors.surfaceRaised,
              borderRadius: shape,
              clipBehavior: Clip.antiAlias,
              child: _layout(context, sheet),
            ),
          ),
        ),
      ),
    );
  }

  Widget _layout(BuildContext context, bool sheet) => LayoutBuilder(
    builder: (context, box) {
      final row = _rows[_index];
      final room = box.maxHeight / MediaQuery.textScalerOf(context).scale(1);
      final head = PayrollAgentWindowHead(
        dashboard: widget.request.dashboard,
        currency: widget.request.section.currency,
        row: row,
        index: _index,
        count: _rows.length,
        compact: sheet,
        forward: _forward,
        onStep: _step,
      );
      final body = ColoredBox(
        color: AppColors.finCollectPopinBody,
        child: Padding(
          padding: EdgeInsets.all(sheet ? AppSpacing.md : AppSpacing.lg),
          child: EtStepSwitcher(
            stepKey: row.staffMemberId,
            forward: _forward,
            child: PayrollAgentWindowBody(
              month: widget.request.dashboard.month,
              currency: widget.request.section.currency,
              row: row,
              months: widget.request.months,
            ),
          ),
        ),
      );
      final foot = PayrollAgentWindowFoot(
        dashboard: widget.request.dashboard,
        row: row,
        onDetail: _detail,
      );
      const line = Divider(height: 1, color: AppColors.border);
      // Trop bas pour tenir la tête et le pied en place : tout défile.
      final low = room < AppDimensions.finCollectPopinPinnedMin;
      final scroll = SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            head,
            body,
            if (low) ...[line, foot],
          ],
        ),
      );
      if (low) return scroll;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(child: scroll),
          line,
          foot,
        ],
      );
    },
  );
}
