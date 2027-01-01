import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_card_dialog.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_candidate.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/motion/assistant_motion.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/shell/assistant_leave_parts.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/identity/duplicates/assistant_duplicate_card.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/identity/duplicates/assistant_duplicate_decision.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La fenêtre des doublons (R5, R6, D6) : les élèves aux mêmes noms, chacun
/// dépliable en comparaison ; un seul candidat est déplié d'office.
class AssistantDuplicateDialog extends StatelessWidget {
  final List<EnrollmentDuplicateCandidate> candidates;
  final AssistantIdentity typed;
  final String typedName;
  final AssistantDuplicateCorrect onCorrect;

  const AssistantDuplicateDialog({
    super.key,
    required this.candidates,
    required this.typed,
    required this.typedName,
    required this.onCorrect,
  });

  static Future<DuplicateDecision> show(
    BuildContext context, {
    required List<EnrollmentDuplicateCandidate> candidates,
    required AssistantIdentity typed,
    required String typedName,
    required AssistantDuplicateCorrect onCorrect,
  }) async =>
      await EteeloCardDialog.show<DuplicateDecision>(
        context,
        AssistantDuplicateDialog(
          candidates: candidates,
          typed: typed,
          typedName: typedName,
          onCorrect: onCorrect,
        ),
      ) ??
      const DuplicateDecision.back();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    void close(DuplicateDecision d) => Navigator.of(context).pop(d);
    final one = candidates.length == 1;
    return AssistantAlertEntrance(
      child: EteeloCardDialog(
        titleStyle: AppTypography.serifDialogTitle,
        eyebrow: l10n.asstDupEyebrow(typedName),
        uppercaseEyebrow: false,
        maxWidth: AppDimensions.asstWideDialogMaxWidth,
        titleMaxLines: 2,
        spreadActions: true,
        title: one
            ? l10n.asstDupTitleOne
            : l10n.asstDupTitleMany(candidates.length),
        leading: const AssistantLeaveBadge(
          icon: Icons.people_outline_rounded,
          ink: AppColors.warning,
        ),
        onClose: () => close(const DuplicateDecision.back()),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.asstDupBody,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            for (final c in candidates)
              AssistantDuplicateCard(
                key: ValueKey(c.studentId),
                candidate: c,
                typed: typed,
                initiallyOpen: one,
                onDecide: close,
                onCorrect: onCorrect,
              ),
          ],
        ),
        actions: [
          EteeloButton.secondary(
            label: l10n.asstDupBack,
            icon: Icons.edit_outlined,
            fullWidth: false,
            onPressed: () => close(const DuplicateDecision.back()),
          ),
          EteeloButton.primary(
            label: one ? l10n.asstDupNotSameOne : l10n.asstDupNotSameMany,
            icon: Icons.arrow_forward_rounded,
            iconTrailing: true,
            fullWidth: false,
            onPressed: () => close(const DuplicateDecision.notSame()),
          ),
        ],
      ),
    );
  }
}
