import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_row_text.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/rows/fe_row_square.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les gestes d'une ligne. Un geste `null` est absent (pas le droit) ; un
/// geste refusé à cette ligne (hors ligne, pas encore envoyé) est grisé.
class FeRowCallbacks {
  final ValueChanged<FirstEnrollmentRow> onOpen;
  final ValueChanged<FirstEnrollmentRow>? onPrint;
  final ValueChanged<FirstEnrollmentRow>? onDeactivate;

  /// Supprimer un brouillon (R15) ; `null` sans le droit d'inscrire.
  final ValueChanged<FirstEnrollmentRow>? onDiscard;

  /// Reprendre un brouillon exige le droit d'inscrire (U7).
  final bool canResume;

  /// En ligne : l'impression n'existe qu'en ligne (contrat §4).
  final bool online;

  const FeRowCallbacks({
    required this.onOpen,
    this.onPrint,
    this.onDeactivate,
    this.onDiscard,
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
      final discard = callbacks.onDiscard;
      final resume = FilledButton.icon(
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
      if (discard == null || !row.isDiscardable) return resume;
      // R15 · Q17 : la corbeille en icône seule, à côté de « Reprendre » ;
      // au-dessus quand le texte agrandi ne les tient plus côte à côte.
      return Wrap(
        alignment: WrapAlignment.end,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          Semantics(
            label: l10n.feDiscardDraftSemantic(feStudentName(row)),
            excludeSemantics: true,
            child: FeRowSquare(
              icon: Icons.delete_outline_rounded,
              tooltip: l10n.feDiscardDraftTooltip,
              gesture: AppColors.error,
              gestureSoft: AppColors.gestureDangerSoft,
              onPressed: () => discard(row),
            ),
          ),
          resume,
        ],
      );
    }
    final print = callbacks.onPrint;
    final deactivate = callbacks.onDeactivate;
    return Wrap(
      alignment: WrapAlignment.end,
      children: [
        if (print != null)
          FeRowSquare(
            icon: Icons.print_outlined,
            tooltip: l10n.fePrintSheet,
            gesture: AppColors.info,
            gestureSoft: AppColors.gestureInfoSoft,
            onPressed: callbacks.online && row.isPrintable
                ? () => print(row)
                : null,
          ),
        if (deactivate != null)
          row.isSuspended
              ? FeRowSquare(
                  icon: Icons.person_remove_outlined,
                  tooltip: l10n.feAlreadyDeactivated,
                  dashed: true,
                  onPressed: null,
                )
              : FeRowSquare(
                  icon: Icons.person_remove_outlined,
                  gesture: AppColors.error,
                  gestureSoft: AppColors.gestureDangerSoft,
                  tooltip: row.isSuspendable
                      ? l10n.feDeactivate
                      : l10n.feDeactivateInProgress,
                  onPressed: row.isSuspendable ? () => deactivate(row) : null,
                ),
        if (withEye)
          FeRowSquare(
            icon: Icons.visibility_outlined,
            tooltip: l10n.feSeeFile,
            tinted: true,
            onPressed: () => callbacks.onOpen(row),
          ),
      ],
    );
  }
}
