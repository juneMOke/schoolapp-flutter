import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Chiffres calculés sur cette tablette » : sans réseau, ou des saisies en attente.
class HrPresenceTabletNote extends StatelessWidget {
  const HrPresenceTabletNote({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.tablet_android_outlined,
          size: AppSpacing.lg,
          color: AppColors.presenceMarkLateInk,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            AppLocalizations.of(context)!.hrPresTabletNote,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.presenceMarkLateInk,
            ),
          ),
        ),
      ],
    ),
  );
}
