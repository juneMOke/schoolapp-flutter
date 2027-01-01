import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Pied de l'étape Tuteurs (spec §4.8) : « Rattacher un parent existant » ·
/// « Saisir un nouveau tuteur », puis la règle « un parent connu se
/// rattache ». Côte à côte, empilés quand la place manque.
class GuardianStepFooter extends StatelessWidget {
  final VoidCallback? onLinkExisting;
  final VoidCallback? onNewGuardian;

  /// Teinte de l'étape (assistant v2.2) : rattacher en fond doux de cette
  /// teinte, saisir en pointillés. `null` garde les deux contours d'origine.
  final Color? tone;

  const GuardianStepFooter({
    super.key,
    this.tone,
    required this.onLinkExisting,
    required this.onNewGuardian,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const shape = RoundedRectangleBorder(borderRadius: AppRadius.brMd);
    final link = OutlinedButton.icon(
      onPressed: onLinkExisting,
      icon: const Icon(Icons.search_rounded, size: 18),
      label: Text(l10n.guardianFooterLinkExisting),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: shape,
        foregroundColor: tone ?? AppColors.terreCuite,
        backgroundColor: tone?.withValues(alpha: 0.05),
        side: BorderSide(color: tone ?? AppColors.terreCuite),
      ),
    );
    final solid = OutlinedButton.icon(
      onPressed: onNewGuardian,
      icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
      label: Text(l10n.guardianNewAction),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: shape,
        side: tone == null ? null : BorderSide.none,
      ),
    );
    final create = tone == null
        ? solid
        : CustomPaint(
            foregroundPainter: const DashedRRectPainter(
              color: AppColors.borderStrong,
              borderRadius: AppRadius.brMd,
            ),
            child: solid,
          );
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) =>
                constraints.maxWidth < AppBreakpoints.guardianHeaderRowMin
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      link,
                      const SizedBox(height: AppSpacing.sm),
                      create,
                    ],
                  )
                : Row(
                    children: [
                      Expanded(child: link),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: create),
                    ],
                  ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.guardianLinkFooterHint,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
