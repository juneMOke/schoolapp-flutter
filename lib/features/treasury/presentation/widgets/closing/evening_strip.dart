import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/eteelo_activatable.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_day.dart';
import 'package:school_app_flutter/features/treasury/domain/services/cash_closing_rules.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_format.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_motion.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La frise « Ce soir » du bandeau (R23) : une pastille par caisse — à
/// clôturer, ouverte, ou l'heure de sa clôture — puis le rapport du jour, qui
/// suit la dernière clôture.
class EveningStrip extends StatelessWidget {
  final TreasuryDay day;
  final Map<String, ClosingBlock?> blocks;
  final ValueChanged<CashDaySummary> onClose;

  /// `null` tant que le rapport ne s'ouvre pas.
  final VoidCallback? onOpenReport;

  const EveningStrip({
    super.key,
    required this.day,
    required this.blocks,
    required this.onClose,
    required this.onOpenReport,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final parts = [
      Text(
        day.isToday ? l10n.treasuryEvening : l10n.treasuryDayShort(day.date),
        style: AppTypography.labelMedium.copyWith(
          color: AppColors.kubaBannerOnMuted,
        ),
      ),
      for (final (index, summary) in day.registers.indexed) ...[
        if (index > 0) const _Then(),
        _register(l10n, summary),
      ],
      const _Then(),
      _report(l10n),
    ];
    // Une seule ligne, qui défile quand elle ne tient pas.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (index, part) in parts.indexed) ...[
            if (index > 0) const SizedBox(width: AppSpacing.sm),
            part,
          ],
        ],
      ),
    );
  }

  Widget _register(AppLocalizations l10n, CashDaySummary summary) {
    final name = summary.register.name;
    final closure = summary.closure;
    if (closure != null && summary.isClosed) {
      final time = TreasuryFormat.time(closure.closedAt);
      return _Chip(
        icon: Icons.check_rounded,
        label: name,
        state: time,
        tooltip: l10n.treasuryEveningClosedTip(time),
        ink: AppColors.finDashTrendUpInk,
      );
    }
    if (!day.isToday) {
      return _Chip(
        icon: Icons.warning_amber_rounded,
        label: name,
        state: l10n.treasuryNotClosed.toLowerCase(),
        ink: AppColors.orDoux,
      );
    }
    final ready = blocks[summary.register.id] == null;
    return _Chip(
      icon: ready ? Icons.lock_outline : Icons.schedule_rounded,
      label: name,
      state: ready ? l10n.treasuryEveningClose : l10n.treasuryEveningOpen,
      tooltip: ready
          ? l10n.treasuryCloseShortcut(name)
          : l10n.treasuryEveningOpenTip,
      ink: AppColors.orDoux,
      onTap: ready ? () => onClose(summary) : null,
    );
  }

  Widget _report(AppLocalizations l10n) {
    final open = onOpenReport;
    return _Chip(
      icon: open == null ? Icons.lock_outline : Icons.description_outlined,
      label: l10n.treasuryEveningReport,
      state: open == null && day.isToday && !day.dayClosed
          ? l10n.treasuryEveningReportAfter
          : null,
      ink: open == null ? AppColors.kubaBannerOnMuted : AppColors.orDoux,
      muted: open == null,
      solid: open != null,
      onTap: open,
    );
  }
}

class _Then extends StatelessWidget {
  const _Then();

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
    child: Icon(
      Icons.chevron_right,
      size: AppSpacing.lg,
      color: AppColors.kubaBannerOnMuted,
    ),
  );
}

/// Une étape : 34 dp à l'œil, 48 au doigt quand elle s'appuie.
class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? state;
  final String? tooltip;
  final Color ink;

  /// Une étape qui n'est pas encore atteinte : tout en retrait.
  final bool muted;

  /// Le but atteint : pastille pleine, encre foncée.
  final bool solid;
  final VoidCallback? onTap;

  const _Chip({
    required this.icon,
    required this.label,
    required this.ink,
    this.state,
    this.tooltip,
    this.onTap,
    this.muted = false,
    this.solid = false,
  });

  @override
  Widget build(BuildContext context) {
    final state = this.state;
    final tap = onTap;
    Widget body(bool focused) => Container(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.treasuryEveningChipHeight,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: solid
            ? ink
            : ink.withValues(
                alpha: muted
                    ? 0.04
                    : tap == null
                    ? 0.12
                    : 0.2,
              ),
        border: Border.all(
          color: focused
              ? AppColors.kubaBannerOn
              : ink.withValues(alpha: muted ? 0.2 : 0.55),
          width: focused ? 2 : 1,
        ),
        borderRadius: AppRadius.brPill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: AppSpacing.lg - 2,
            color: solid ? AppColors.textPrimary : ink,
          ),
          const SizedBox(width: AppSpacing.xs + 2),
          Flexible(
            child: Text.rich(
              TextSpan(
                text: label,
                style: AppTypography.labelMedium.copyWith(
                  color: solid
                      ? AppColors.textPrimary
                      : muted
                      ? ink
                      : AppColors.kubaBannerOn,
                  fontWeight: FontWeight.w700,
                ),
                children: [
                  if (state != null)
                    TextSpan(
                      text: ' · $state',
                      style: TextStyle(color: ink, fontWeight: FontWeight.w500),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    Widget sized(bool focused) => ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.minTouchTarget,
      ),
      child: Center(widthFactor: 1, heightFactor: 1, child: body(focused)),
    );
    final chip = tap == null
        ? sized(false)
        : Semantics(
            button: true,
            child: EteeloActivatable(
              onActivate: tap,
              builder: (_, highlight) => sized(highlight.focused),
            ),
          );
    final tip = tooltip;
    return TreasuryPop(
      trigger: (icon, state),
      child: tip == null
          ? chip
          : Tooltip(message: tip, excludeFromSemantics: true, child: chip),
    );
  }
}
