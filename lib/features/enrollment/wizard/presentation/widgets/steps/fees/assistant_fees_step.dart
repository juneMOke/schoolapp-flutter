import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_charges/enrollment_reductions_section.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/enrollment_fee_summary.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_cubit.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_state.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/fees/assistant_fee_cards.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Étape Frais (R13, V3) : les réductions de l'élève (D2, section v1), puis
/// « À payer à l'inscription » (inscription, dossier, admission), le total de
/// l'année et son détail, lus dans le barème local.
class AssistantFeesStep extends StatelessWidget {
  const AssistantFeesStep({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<AssistantCubit, AssistantState>(
      buildWhen: (a, b) =>
          a.tariffs != b.tariffs || a.form.target != b.form.target,
      builder: (context, state) {
        final levelId = state.form.target.levelId;
        final Widget body;
        if (levelId == null) {
          body = _Muted(l10n.asstFeesNoTarget);
        } else if (state.tariffs == null) {
          body = const LinearProgressIndicator();
        } else if (state.tariffsFailed) {
          body = _Muted(l10n.asstFeesReadFailed);
        } else {
          final summary = EnrollmentFeeSummary.of(
            tariffs: state.tariffs!,
            schoolLevelId: levelId,
          );
          final withheld =
              summary.isEmpty &&
              !PermissionGate.allows(context, const [Perm.financeGridRead]);
          body = withheld
              ? _Muted(l10n.asstFeesWithheld)
              : summary.isEmpty
              ? _Muted(l10n.asstFeesEmpty)
              : AssistantFeeCards(summary: summary, state: state);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Les réductions d'abord : on les saisit, puis on lit les frais.
            // La section s'escamote seule quand l'école n'en propose pas.
            EnrollmentReductionsSection(
              enrollmentId: state.enrollmentId,
              illustrated: true,
            ),
            body,
            const SizedBox(height: AppSpacing.lg),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.lock_outline_rounded,
                  size: AppDimensions.asstStepGlyphCompact,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.asstFeesNote,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _Muted extends StatelessWidget {
  final String text;

  const _Muted(this.text);

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
  );
}
