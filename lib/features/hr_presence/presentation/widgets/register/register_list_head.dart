import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_labels.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_tone.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'en-tête terre cuite de la liste ; le chargement le montre aussi.
class RegisterListHeader extends StatelessWidget {
  const RegisterListHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = AppTypography.labelMedium.copyWith(
      color: AppColors.textOnDark,
      fontWeight: FontWeight.w700,
    );
    return Container(
      color: AppColors.terreCuite,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: Row(
        children: [
          Expanded(flex: 5, child: Text(l10n.hrPresRegColAgent, style: style)),
          const SizedBox(width: AppSpacing.sm),
          SizedBox(
            width: AppDimensions.hrPresRegStatusColumn,
            child: Text(l10n.hrPresRegColStatus, style: style),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(flex: 4, child: Text(l10n.hrPresRegColLate, style: style)),
        ],
      ),
    );
  }
}

/// « Touchez un statut (retouchez-le pour l'effacer) », ses trois teintes, et
/// combien d'incidents attendent un motif.
class RegisterListLegend extends StatelessWidget {
  final int toJustify;

  /// Sans droit, ou sur un jour figé, le mode d'emploi n'a pas lieu d'être.
  final bool showGesture;

  const RegisterListLegend({
    super.key,
    required this.toJustify,
    required this.showGesture,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final caption = AppTypography.bodySmall.copyWith(
      color: AppColors.textMutedAa,
    );
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (showGesture)
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _noted(
                Icons.back_hand_outlined,
                Text(l10n.hrPresRegLegend, style: caption),
                AppColors.textMutedAa,
              ),
              for (final status in const [
                PresenceStatus.present,
                PresenceStatus.late,
                PresenceStatus.absent,
              ])
                _chip(
                  PresenceTone.of(status),
                  PresenceLabels.status(l10n, status),
                ),
            ],
          ),
        if (toJustify > 0)
          _noted(
            Icons.error_outline,
            Text(
              l10n.presenceMarkToJustify(toJustify),
              style: caption.copyWith(
                color: AppColors.presenceMarkLateInk,
                fontWeight: FontWeight.w600,
              ),
            ),
            AppColors.presenceMarkLateInk,
          ),
      ],
    );
  }

  static Widget _noted(IconData icon, Widget text, Color color) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: AppSpacing.tight,
    children: [
      Icon(icon, size: AppSpacing.lg, color: color),
      Flexible(child: text),
    ],
  );

  Widget _chip(PresenceTone tone, String label) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs / 2,
    ),
    decoration: BoxDecoration(
      color: tone.soft,
      borderRadius: AppRadius.brPill,
      border: Border.all(color: tone.border),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xs,
      children: [
        Icon(tone.icon, size: AppSpacing.md, color: tone.ink),
        Text(label, style: AppTypography.labelSmall.copyWith(color: tone.ink)),
      ],
    ),
  );
}
