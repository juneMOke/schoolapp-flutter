import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/kuba_pattern_layer.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_day.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_format.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_motion.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'en-tête d'une carte « caisse du jour » : le pavé de la devise, le nom, la
/// date longue et la pastille d'état.
class DayCardHeader extends StatelessWidget {
  final CashDaySummary summary;
  final DateTime date;
  final bool isToday;

  const DayCardHeader({
    super.key,
    required this.summary,
    required this.date,
    required this.isToday,
  });

  static const _besideMaxScale = 1.15;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final register = summary.register;
    final pill = _pill(l10n);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: TreasuryTones.gradient(register.currency),
      ),
      child: Stack(
        children: [
          const KubaPatternLayer(),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg + 2,
              vertical: AppSpacing.md + 2,
            ),
            child: _content(context, l10n, pill),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, AppLocalizations l10n, Widget pill) {
    final register = summary.register;
    final name = Row(
      children: [
        Container(
          width: AppDimensions.treasuryIconBox,
          height: AppDimensions.treasuryIconBox,
          decoration: BoxDecoration(
            color: DashboardTones.inkValeur.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(
              AppDimensions.treasuryIconBoxRadius,
            ),
          ),
          child: Icon(
            summary.isClosed ? Icons.lock_outline : Icons.payments_outlined,
            size: AppSpacing.lg + 3,
            color: DashboardTones.inkValeur,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                register.name.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.eyebrow.copyWith(color: AppColors.orDoux),
              ),
              Text(
                l10n.treasuryDayLong(date),
                style: AppTypography.labelSmall.copyWith(
                  color: DashboardTones.inkSousLigne,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    final state = TreasuryPop(trigger: summary.isClosed, child: pill);
    // Au texte agrandi, la pastille passe sous le nom plutôt que de tronquer
    // l'état de la caisse.
    if (MediaQuery.textScalerOf(context).scale(1) > _besideMaxScale) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          name,
          const SizedBox(height: AppSpacing.sm),
          state,
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: name),
        const SizedBox(width: AppSpacing.sm),
        // Trop longue, elle passe sur deux lignes : jamais tronquée.
        ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimensions.treasuryStatePillMax,
          ),
          child: state,
        ),
      ],
    );
  }

  /// Ouverte · à clôturer (aujourd'hui), Clôturée 17:45 (· écart), ou
  /// Non clôturée (jour passé).
  Widget _pill(AppLocalizations l10n) {
    final closure = summary.closure;
    if (closure != null && closure.locksRegister) {
      final time = TreasuryFormat.time(closure.closedAt);
      return _Pill(
        icon: Icons.lock_outline,
        label: closure.hasGap
            ? l10n.treasuryClosedAtGapShort(time)
            : l10n.treasuryClosedAtShort(time),
        ink: closure.hasGap ? AppColors.paveInkReste : AppColors.paveInkPercu,
      );
    }
    if (isToday) {
      return _Pill(
        icon: Icons.schedule,
        label: l10n.treasuryOpenToClose,
        ink: AppColors.paveInkAttendu,
      );
    }
    return _Pill(
      icon: Icons.warning_amber_outlined,
      label: l10n.treasuryNotClosed,
      ink: AppColors.paveInkAttendu,
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color ink;

  const _Pill({required this.icon, required this.label, required this.ink});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm + 2,
      vertical: AppSpacing.xs,
    ),
    decoration: BoxDecoration(
      color: ink.withValues(alpha: 0.22),
      borderRadius: AppRadius.brPill,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: AppSpacing.md, color: ink),
        const SizedBox(width: AppSpacing.xs),
        // L'état passe à la ligne s'il le faut ; il n'est jamais tronqué.
        Flexible(
          child: Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: ink,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}
