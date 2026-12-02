import 'package:flutter/material.dart';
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

  const GuardianStepFooter({
    super.key,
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
        foregroundColor: AppColors.terreCuite,
        side: const BorderSide(color: AppColors.terreCuite),
      ),
    );
    final create = OutlinedButton.icon(
      onPressed: onNewGuardian,
      icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
      label: Text(l10n.guardianNewAction),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: shape,
      ),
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
