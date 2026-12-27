import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/recap/hr_recap_closing.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_decide_list.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_gestures.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Au téléphone, ce qui reste à faire et son geste, toujours sous le pouce. Un
/// mois clos n'attend plus rien : la barre s'efface.
class RecapPhoneBar extends StatelessWidget {
  final HrRecapClosing closing;
  final bool busy;

  const RecapPhoneBar({super.key, required this.closing, required this.busy});

  @override
  Widget build(BuildContext context) {
    final content = _content(context);
    if (content == null) return const SizedBox.shrink();
    final (text, button) = content;
    // La barre basse sort du corps de la page : elle en reprend le fond.
    return ColoredBox(
      color: AppColors.surfaceCool,
      child: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          decoration: const BoxDecoration(
            color: AppColors.bleuProfond,
            borderRadius: AppRadius.brLg,
          ),
          child: Row(
            spacing: AppSpacing.md,
            children: [
              // Le texte passe à la ligne : jamais coupé.
              Expanded(
                child: Text(
                  text,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textOnDark,
                  ),
                ),
              ),
              ?button,
            ],
          ),
        ),
      ),
    );
  }

  (String, Widget?)? _content(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final gestures = RecapGestures(context);
    final recap = closing.recap;
    if (closing.isClosed) return null;
    if (recap.unscoredDays.isNotEmpty) {
      return (
        l10n.hrPresRecapBarToMark(recap.unscored),
        _button(
          l10n.hrPresRecapBarToMarkAction,
          Icons.arrow_forward,
          () => gestures.openDay(recap.unscoredDays.first.date),
        ),
      );
    }
    final absences = closing.toDecide;
    if (absences.isNotEmpty) {
      final rows = {
        for (final row in recap.staff) row.agent.staffMemberId: row,
      };
      final kept = absences.any(
        (a) => RecapDecideList.withheld(recap, rows[a.staffMemberId]),
      );
      return (
        l10n.hrPresRecapBarToDecide(absences.length),
        !gestures.canWrite
            ? null
            : _button(
                kept
                    ? l10n.hrPresRecapKeepAll(absences.length)
                    : l10n.hrPresRecapConfirmAll(absences.length),
                Icons.check,
                () => unawaited(gestures.retain(absences, kept: kept)),
              ),
      );
    }
    if (!gestures.canClose) return null;
    if (closing.canClose) {
      return (
        [
          l10n.hrPresRecapBarReady,
          if (recap.hasPay)
            l10n.hrPresRecapBarToPay(
              RecapText.amounts(recap, (a) => a.grossAfterAbsenceInCents),
            ),
        ].join(' · '),
        KubaButton(
          label: l10n.hrPresRecapDialogClose,
          icon: Icons.lock_outline,
          height: AppDimensions.minTouchTarget,
          busy: busy,
          onPressed: () => unawaited(gestures.close(recap)),
        ),
      );
    }
    return switch (recap.closableFrom) {
      final from? when recap.toDate => (
        l10n.hrPresRecapBarFrom(RecapText.day(context, from)),
        null,
      ),
      _ => null,
    };
  }

  static Widget _button(String label, IconData icon, VoidCallback onPressed) =>
      FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: AppSpacing.lg),
        label: Text(label),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.orDoux,
          foregroundColor: AppColors.financeInk,
          minimumSize: const Size(0, AppDimensions.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.brMd),
          textStyle: AppTypography.labelLarge.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      );
}
