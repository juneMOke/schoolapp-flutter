import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_day.dart';
import 'package:school_app_flutter/features/treasury/domain/services/cash_closing_rules.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/closing/day_card_closed.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_note.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le pied d'une carte du jour : « Clôturer la caisse » (ou ce qui l'en
/// empêche), la clôture enregistrée, ou un jour passé qu'on n'a pas clôturé.
class DayCardFooter extends StatelessWidget {
  final CashDaySummary summary;
  final ClosingBlock? block;
  final int pendingSyncCount;
  final VoidCallback? onClose;
  final VoidCallback? onReopen;

  /// « Voir et confirmer » : montre la ligne qui attend sa réponse.
  final VoidCallback onSeeAwaiting;

  const DayCardFooter({
    super.key,
    required this.summary,
    required this.block,
    required this.pendingSyncCount,
    required this.onSeeAwaiting,
    this.onClose,
    this.onReopen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final closure = summary.closure;
    if (closure != null && closure.locksRegister) {
      return DayCardClosed(closure: closure, onReopen: onReopen);
    }
    final block = this.block;
    if (block == ClosingBlock.notToday) {
      return TreasuryNote(
        icon: Icons.warning_amber_rounded,
        tone: TreasuryTones.pending,
        lead: l10n.treasuryDayMissedLead,
        text: l10n.treasuryDayMissedFoot,
      );
    }
    if (block == ClosingBlock.noRight) {
      return TreasuryNote(
        icon: Icons.visibility_outlined,
        tone: TreasuryTones.neutral,
        text: l10n.treasuryReadOnlyCashier,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _CloseLine(onClose: block == null ? onClose : null),
        if (_reason(l10n, block) case final reason?) ...[
          const SizedBox(height: AppSpacing.sm),
          reason,
        ],
      ],
    );
  }

  Widget? _reason(AppLocalizations l10n, ClosingBlock? block) {
    final text = switch (block) {
      ClosingBlock.sunday => l10n.treasuryCloseSunday,
      ClosingBlock.offline => l10n.treasuryCloseOffline,
      ClosingBlock.pendingSync => l10n.treasuryClosePending(pendingSyncCount),
      ClosingBlock.pendingAfterClosure => l10n.treasuryCloseAfterClosurePending(
        summary.pendingAfterClosureCount,
      ),
      _ => null,
    };
    if (text == null) return null;
    final awaiting = block == ClosingBlock.pendingAfterClosure;
    return TreasuryNote(
      icon: switch (block) {
        ClosingBlock.pendingAfterClosure => Icons.history,
        ClosingBlock.offline => Icons.cloud_off_outlined,
        ClosingBlock.pendingSync => Icons.upload_outlined,
        _ => Icons.info_outline,
      },
      tone: TreasuryTones.pending,
      text: text,
      action: !awaiting
          ? null
          : TextButton(
              onPressed: onSeeAwaiting,
              style: TextButton.styleFrom(
                foregroundColor: TreasuryTones.pending.ink,
                minimumSize: const Size(0, AppDimensions.minTouchTarget),
              ),
              child: Text(l10n.treasurySeeAndConfirm),
            ),
    );
  }
}

/// Le rappel de la vérification, et le bouton à sa droite ; dessous sur une
/// carte étroite.
class _CloseLine extends StatelessWidget {
  final VoidCallback? onClose;

  const _CloseLine({required this.onClose});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hint = Text(
      l10n.treasuryCloseHint,
      style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
    );
    final button = KubaButton(
      label: l10n.treasuryCloseButton,
      icon: Icons.lock_outline,
      onPressed: onClose,
    );
    return LayoutBuilder(
      builder: (context, box) =>
          box.maxWidth < AppDimensions.treasuryAnswersTwoColumnsMin
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                hint,
                const SizedBox(height: AppSpacing.md),
                button,
              ],
            )
          : Row(
              children: [
                Expanded(child: hint),
                const SizedBox(width: AppSpacing.md),
                button,
              ],
            ),
    );
  }
}
