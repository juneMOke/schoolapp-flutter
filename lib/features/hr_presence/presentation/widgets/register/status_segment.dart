import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_tone.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Présent · Retard · Absent » d'une ligne : l'actif se remplit de sa
/// teinte ; le retoucher l'efface.
class StatusSegment extends StatelessWidget {
  static const _choices = [
    PresenceStatus.present,
    PresenceStatus.late,
    PresenceStatus.absent,
  ];

  final String agent;
  final PresenceStatus selected;
  final ValueChanged<PresenceStatus> onChoose;

  const StatusSegment({
    super.key,
    required this.agent,
    required this.selected,
    required this.onChoose,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      container: true,
      label: agent,
      explicitChildNodes: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xs / 2),
        decoration: BoxDecoration(
          color: AppColors.finFeesDateSoft,
          borderRadius: AppRadius.brMd,
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            for (final status in _choices)
              Expanded(child: _choice(context, l10n, status)),
          ],
        ),
      ),
    );
  }

  Widget _choice(
    BuildContext context,
    AppLocalizations l10n,
    PresenceStatus status,
  ) {
    final active = status == selected;
    final tone = PresenceTone.of(status);
    final ink = active ? AppColors.textOnDark : AppColors.textSecondary;
    final label = switch (status) {
      PresenceStatus.present => l10n.presenceMarkStatusPresent,
      PresenceStatus.late => l10n.hrPresRegMarkLateShort,
      PresenceStatus.absent => l10n.hrPresRegMarkAbsent,
      PresenceStatus.none => '',
    };
    return Semantics(
      button: true,
      selected: active,
      label: label,
      excludeSemantics: true,
      onTap: () => onChoose(status),
      child: InkWell(
        onTap: () => onChoose(status),
        borderRadius: AppRadius.brSm,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppMotion.standard,
          curve: AppMotion.glide,
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          decoration: BoxDecoration(
            color: active ? tone.color : null,
            borderRadius: AppRadius.brSm,
          ),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(tone.icon, size: AppSpacing.lg, color: ink),
                const SizedBox(width: AppSpacing.tight),
                Text(
                  label,
                  style: AppTypography.labelMedium.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
