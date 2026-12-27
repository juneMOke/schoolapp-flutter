import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/refresh/page_refresh_scope.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « À jour » ou « Hors ligne · chiffres de 14:32 ». La toucher relit la page :
/// c'est le bouton « Actualiser » de l'écran.
class TreasurySyncPill extends StatefulWidget {
  final bool offline;

  /// L'heure des chiffres affichés ; `null` sans chiffres.
  final DateTime? readAt;

  const TreasurySyncPill({
    super.key,
    required this.offline,
    required this.readAt,
  });

  @override
  State<TreasurySyncPill> createState() => _TreasurySyncPillState();
}

class _TreasurySyncPillState extends State<TreasurySyncPill> {
  var _busy = false;

  Future<void> _run(Future<void> Function() refresh) async {
    setState(() => _busy = true);
    try {
      await refresh();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final refresh = PageRefreshScope.maybeOf(context);
    final readAt = widget.readAt;
    final offline = widget.offline;
    final label = !offline
        ? l10n.statusSynced
        : readAt == null
        ? l10n.treasuryPillOfflineNoFigures
        : l10n.treasuryPillOffline(TreasuryFormat.readAt(l10n, readAt));
    final ink = offline ? AppColors.textSecondary : AppColors.treasuryCdfInk;
    final pill = Material(
      color: offline ? AppColors.surfaceAlt : AppColors.treasuryCdfSoft,
      borderRadius: AppRadius.brPill,
      child: InkWell(
        borderRadius: AppRadius.brPill,
        onTap: refresh == null || _busy ? null : () => _run(refresh),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  offline
                      ? Icons.cloud_off_outlined
                      : Icons.cloud_done_outlined,
                  size: AppDimensions.financeRowIconSize,
                  color: ink,
                ),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    label,
                    style: AppTypography.labelMedium.copyWith(color: ink),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return refresh == null
        ? pill
        : Tooltip(message: l10n.treasuryRefreshTooltip, child: pill);
  }
}
