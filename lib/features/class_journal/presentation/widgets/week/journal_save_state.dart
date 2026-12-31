import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/offline/online_only.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_journal/presentation/bloc/journal_week_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que devient la saisie : en cours d'écriture, gardée sur l'appareil,
/// partie. Annoncé aux lecteurs d'écran.
class JournalSaveState extends StatelessWidget {
  final JournalWeekState state;

  const JournalSaveState({super.key, required this.state});

  @override
  Widget build(BuildContext context) => OnlineOnly(
    builder: (context, online) {
      final l10n = AppLocalizations.of(context)!;
      final (icon, text, color) = state.saving
          ? (Icons.sync_rounded, l10n.crsJnSaving, AppColors.kubaBannerOnMuted)
          : state.saveFailed
          ? (
              Icons.error_outline_rounded,
              l10n.crsJnNotSaved,
              AppColors.crsJnLateOnDark,
            )
          : !online || state.hasPending
          ? (
              Icons.tablet_android_rounded,
              l10n.crsJnKept,
              AppColors.crsJnDoneOnDark,
            )
          : (
              Icons.cloud_done_outlined,
              l10n.crsJnAutosave,
              AppColors.crsJnDoneOnDark,
            );
      return Semantics(
        liveRegion: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.tight,
          children: [
            Icon(icon, size: AppDimensions.crsMetaIcon, color: color),
            Flexible(
              child: Text(
                text,
                style: AppTypography.resultsBannerText.copyWith(color: color),
              ),
            ),
          ],
        ),
      );
    },
  );
}
