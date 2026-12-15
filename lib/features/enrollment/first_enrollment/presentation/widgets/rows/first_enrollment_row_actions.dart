import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les gestes d'une ligne. Un geste `null` est absent (pas le droit) ; un
/// geste refusé à cette ligne (hors ligne, pas encore envoyé) est grisé.
class FeRowCallbacks {
  final ValueChanged<FirstEnrollmentRow> onOpen;
  final ValueChanged<FirstEnrollmentRow>? onPrint;
  final ValueChanged<FirstEnrollmentRow>? onDeactivate;

  /// Reprendre un brouillon exige le droit d'inscrire (U7).
  final bool canResume;

  /// En ligne : l'impression n'existe qu'en ligne (contrat §4).
  final bool online;

  const FeRowCallbacks({
    required this.onOpen,
    this.onPrint,
    this.onDeactivate,
    this.canResume = true,
    this.online = true,
  });
}

/// Imprimer la fiche · désactiver · voir le dossier ; un brouillon a
/// « Reprendre » à la place. [withEye] : l'œil n'est pas répété là où la
/// carte le porte déjà en tête.
class FeRowActions extends StatelessWidget {
  final FirstEnrollmentRow row;
  final FeRowCallbacks callbacks;
  final bool withEye;

  const FeRowActions({
    super.key,
    required this.row,
    required this.callbacks,
    this.withEye = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (row.isDraft) {
      if (!callbacks.canResume) return const SizedBox.shrink();
      return FilledButton.icon(
        onPressed: () => callbacks.onOpen(row),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.bleuProfond,
          minimumSize: const Size(0, AppDimensions.minTouchTarget),
        ),
        iconAlignment: IconAlignment.end,
        icon: const Icon(
          Icons.arrow_forward,
          size: AppDimensions.kubaBannerActionIcon,
        ),
        label: Text(l10n.feResume),
      );
    }
    final print = callbacks.onPrint;
    final deactivate = callbacks.onDeactivate;
    return Wrap(
      alignment: WrapAlignment.end,
      children: [
        if (print != null)
          _Square(
            icon: Icons.print_outlined,
            tooltip: l10n.fePrintSheet,
            onPressed: callbacks.online && row.isPrintable
                ? () => print(row)
                : null,
          ),
        if (deactivate != null)
          row.isSuspended
              ? _Square(
                  icon: Icons.person_remove_outlined,
                  tooltip: l10n.feAlreadyDeactivated,
                  dashed: true,
                  onPressed: null,
                )
              : _Square(
                  icon: Icons.person_remove_outlined,
                  tooltip: row.isSuspendable
                      ? l10n.feDeactivate
                      : l10n.feDeactivateInProgress,
                  onPressed: row.isSuspendable ? () => deactivate(row) : null,
                ),
        if (withEye)
          _Square(
            icon: Icons.visibility_outlined,
            tooltip: l10n.feSeeFile,
            tinted: true,
            onPressed: () => callbacks.onOpen(row),
          ),
      ],
    );
  }
}

class _Square extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool tinted;
  final bool dashed;

  const _Square({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.tinted = false,
    this.dashed = false,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppDimensions.filterNavRowRadius);
    // Ligne survolée : l'œil se remplit, comme sur la maquette.
    final filled = tinted && EteeloColumnRowHover.of(context);
    final button = IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      // Un carré compact (maquette) dans une cible tactile de 48 dp.
      style: IconButton.styleFrom(
        fixedSize: const Size.square(AppDimensions.feRowActionSquare),
        minimumSize: const Size.square(AppDimensions.feRowActionSquare),
        tapTargetSize: MaterialTapTargetSize.padded,
        padding: EdgeInsets.zero,
        animationDuration: AppMotion.micro,
        foregroundColor: filled
            ? AppColors.textOnDark
            : tinted
            ? AppColors.bleuArdoise
            : AppColors.textPrimary,
        disabledForegroundColor: AppColors.textMuted,
        backgroundColor: filled
            ? AppColors.bleuProfond
            : tinted
            ? DashboardTones.teinte(AppColors.bleuArdoise, feSoftPercent)
            : AppColors.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: dashed
              ? BorderSide.none
              : const BorderSide(color: AppColors.border),
        ),
      ),
      icon: Icon(icon, size: AppDimensions.kubaBannerActionIcon),
    );
    if (!dashed) return button;
    // Élève déjà désactivé : l'icône inactive en pointillé (§4.3).
    return CustomPaint(
      foregroundPainter: DashedRRectPainter(
        color: AppColors.textMuted,
        borderRadius: radius,
      ),
      child: button,
    );
  }
}
