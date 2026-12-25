import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_replacement.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_state.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Note de MBAYA NUMBI Emmanuel modifiée · Mathématiques · 14 → 16 », avec
/// « Annuler » pendant 5 secondes (R8, M7).
void showCoteReplacement(
  BuildContext context,
  CoteSaisieReady state,
  CoteReplacement replacement, {
  required VoidCallback onUndo,
}) {
  final l10n = AppLocalizations.of(context)!;
  final key = replacement.key;
  final eleve = state.eleves
      .where((e) => e.studentId == key.studentId)
      .firstOrNull;
  final cours = state.cours.where((c) => c.coursId == key.coursId).firstOrNull;
  if (eleve == null || cours == null) return;
  final messenger = ScaffoldMessenger.of(context);
  // Au téléphone, le message prend la largeur ; ailleurs, la maquette.
  final width = MediaQuery.sizeOf(context).width - AppSpacing.lg * 2;
  final name = PersonNameFormat.full(
    lastName: eleve.lastName,
    surname: eleve.middleName,
    firstName: eleve.firstName,
  );
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: AppMotion.coteUndo,
        behavior: SnackBarBehavior.floating,
        width: width.clamp(0, AppDimensions.coteNoticeWidth).toDouble(),
        backgroundColor: AppColors.bleuProfond,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.coteNoticeRadius),
        ),
        content: Row(
          children: [
            const Icon(
              Icons.edit_outlined,
              size: AppDimensions.detailMiniIconSize,
              color: AppColors.orDoux,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.coteReplacedTitle(name),
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.textOnDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    l10n.coteReplacedDetail(
                      cours.branche,
                      CoteLabels.shown(l10n, replacement.before),
                      CoteLabels.shown(l10n, replacement.after),
                    ),
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.kubaBannerOnMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            FilledButton(
              onPressed: () {
                messenger.hideCurrentSnackBar();
                onUndo();
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.orDoux,
                foregroundColor: AppColors.bleuProfond,
                minimumSize: const Size(0, AppDimensions.minTouchTarget),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppDimensions.coteListItemRadius,
                  ),
                ),
                textStyle: AppTypography.labelLarge.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: Text(l10n.coteReplacedUndo),
            ),
          ],
        ),
      ),
    );
}
