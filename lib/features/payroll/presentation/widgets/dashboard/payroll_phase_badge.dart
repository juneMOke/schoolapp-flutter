import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_bloom.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_month_view.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_tone.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_dash_cells.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'état de la paie du mois, posé sur le bandeau : il éclot quand il change.
class PayrollPhaseBadge extends StatelessWidget {
  final PayrollPhase phase;

  const PayrollPhaseBadge({super.key, required this.phase});

  @override
  Widget build(BuildContext context) {
    final tone = PayrollTone.of(phase);
    return EtBloomScope(
      key: ValueKey(phase),
      count: 1,
      duration: AppMotion.modeSwitch,
      step: Duration.zero,
      child: EtBloom(
        index: 0,
        child: PayrollDashPill(
          label: PayrollLabels.phase(AppLocalizations.of(context)!, phase),
          icon: switch (phase) {
            PayrollPhase.draft || PayrollPhase.returning => Icons.edit_outlined,
            PayrollPhase.submitted ||
            PayrollPhase.submitting => Icons.send_outlined,
            PayrollPhase.paid => Icons.check_circle_outline_rounded,
            _ => Icons.lock_outline_rounded,
          },
          ink: phase == PayrollPhase.draft ? AppColors.textSecondary : tone.ink,
          soft: tone.soft,
        ),
      ),
    );
  }
}
