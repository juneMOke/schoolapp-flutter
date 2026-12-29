import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_card_dialog.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/forms/dossier_leave_summary.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/motion/assistant_motion.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/shell/assistant_leave_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que la sortie abandonne : quitter le dossier, annuler une section,
/// annuler « Modifier le dossier » (R8).
enum DossierLeaveKind { leave, cancelOne, cancelAll }

/// La fenêtre de sortie (R8, I8), au dessin de la sortie de l'assistant :
/// la carte de l'élève et les sections touchées, puis « Quitter sans
/// enregistrer » · « Continuer la modification ». Rend `true` pour quitter.
class DossierLeaveDialog extends StatelessWidget {
  final DossierLeaveKind kind;
  final DossierLeaveStudent student;
  final List<DossierSection> touched;

  const DossierLeaveDialog({
    super.key,
    required this.kind,
    required this.student,
    required this.touched,
  });

  static Future<bool> show(
    BuildContext context, {
    required DossierLeaveKind kind,
    required DossierLeaveStudent student,
    required List<DossierSection> touched,
  }) async =>
      await EteeloCardDialog.show<bool>(
        context,
        DossierLeaveDialog(kind: kind, student: student, touched: touched),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    void close(bool leave) => Navigator.of(context).pop(leave);
    final text = AppTypography.bodyMedium.copyWith(
      color: AppColors.textPrimary,
    );
    var line = 0;
    // Les lignes arrivent en cascade, comme dans la sortie de l'assistant.
    Widget cascade(Widget w) => AssistantRise(
      delay:
          AppMotion.entrance -
          AppMotion.lineStagger +
          AppMotion.lineStagger * ++line,
      child: w,
    );
    return AssistantAlertEntrance(
      child: EteeloCardDialog(
        titleStyle: AppTypography.serifDialogTitle,
        eyebrow: l10n.pdLeaveEyebrow,
        uppercaseEyebrow: false,
        maxWidth: PdDim.leaveDialogMaxWidth,
        title: switch (kind) {
          DossierLeaveKind.leave => l10n.pdLeaveTitle,
          DossierLeaveKind.cancelOne => l10n.pdLeaveCancelOneTitle,
          DossierLeaveKind.cancelAll => l10n.pdLeaveCancelAllTitle,
        },
        leading: const AssistantPulseRing(
          color: AppColors.error,
          delay: AppMotion.alertRingDelay,
          borderRadius: AppRadius.brMd,
          child: AssistantLeaveBadge(
            icon: Icons.error_outline_rounded,
            ink: AppColors.error,
          ),
        ),
        onClose: () => close(false),
        onSubmit: () => close(false),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            cascade(Text(l10n.pdLeaveLead(touched.length), style: text)),
            const SizedBox(height: AppSpacing.md),
            cascade(DossierLeaveSummary(student: student, touched: touched)),
            const SizedBox(height: AppSpacing.md),
            cascade(
              AssistantLeaveLine(
                icon: Icons.restart_alt_rounded,
                tint: AppColors.error,
                child: Text(l10n.pdLeaveLost, style: text),
              ),
            ),
            cascade(
              AssistantLeaveLine(
                icon: Icons.check_rounded,
                tint: AppColors.success,
                child: Text(l10n.pdLeaveKeep, style: text),
              ),
            ),
          ],
        ),
        actions: [
          OutlinedButton.icon(
            onPressed: () => close(true),
            icon: const Icon(Icons.delete_outline_rounded),
            label: Text(l10n.pdLeaveDiscard),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              backgroundColor: AppColors.surfaceRaised,
              minimumSize: const Size(0, AppDimensions.minTouchTarget),
              side: const BorderSide(color: AppColors.error),
              textStyle: AppTypography.labelLarge,
              shape: const StadiumBorder(),
            ),
          ),
          EteeloButton.primary(
            label: l10n.pdLeaveStay,
            icon: Icons.edit_outlined,
            onPressed: () => close(false),
            fullWidth: false,
          ),
        ],
      ),
    );
  }
}
