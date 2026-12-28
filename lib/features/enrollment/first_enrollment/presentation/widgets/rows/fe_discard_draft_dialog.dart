import 'package:dartz/dartz.dart' show Either;
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_card_dialog.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_row_text.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/motion/assistant_motion.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/shell/assistant_leave_dialog.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/shell/assistant_leave_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Efface le brouillon ; `Right(false)` : il n'y avait plus rien à effacer.
typedef FeDiscardDraft = Future<Either<Failure, bool>> Function(String id);

/// Ce que la fenêtre de suppression a fait.
enum FeDiscardResult {
  /// La secrétaire a gardé le brouillon.
  kept,

  /// Le brouillon est effacé.
  discarded,

  /// Il n'y avait plus rien à effacer (confirmé, synchronisé ou supprimé
  /// ailleurs entre-temps) : la liste est relue, sans annoncer de suppression.
  gone,
}

/// « Supprimer ce brouillon ? » (v2.2, R15, I16, img23). Le geste se fait
/// dans la fenêtre : réussi, elle se ferme et rend `true` ; échoué, elle
/// reste, avec le message. « Garder le brouillon » est le bouton par défaut
/// (Ctrl+Entrée, Échap, la croix).
///
/// Mouvement (M9, Q15) : la popin du socle — voile, montée de 14 px de 0,97
/// à 1 (feuille sous 760), sortie qui descend et s'efface (220 ms) ; un
/// cercle rouge pulse deux fois autour de l'icône.
class FeDiscardDraftDialog extends StatefulWidget {
  final FirstEnrollmentRow row;
  final FeDiscardDraft discard;

  const FeDiscardDraftDialog({
    super.key,
    required this.row,
    required this.discard,
  });

  static Future<FeDiscardResult> show(
    BuildContext context, {
    required FirstEnrollmentRow row,
    required FeDiscardDraft discard,
  }) async =>
      await Navigator.of(context, rootNavigator: true).push<FeDiscardResult>(
        EtPopinRoute<FeDiscardResult>(
          barrierLabel: MaterialLocalizations.of(
            context,
          ).modalBarrierDismissLabel,
          builder: (_) => FeDiscardDraftDialog(row: row, discard: discard),
        ),
      ) ??
      FeDiscardResult.kept;

  @override
  State<FeDiscardDraftDialog> createState() => _FeDiscardDraftDialogState();
}

class _FeDiscardDraftDialogState extends State<FeDiscardDraftDialog> {
  bool _busy = false;
  bool _failed = false;

  Future<void> _discard() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    final result = await widget.discard(widget.row.enrollmentId);
    if (!mounted) return;
    final outcome = result.fold<FeDiscardResult?>(
      (_) => null,
      (erased) => erased ? FeDiscardResult.discarded : FeDiscardResult.gone,
    );
    if (outcome != null) {
      Navigator.of(context).pop(outcome);
      return;
    }
    setState(() {
      _busy = false;
      _failed = true;
    });
  }

  void _keep() {
    if (!_busy) Navigator.of(context).pop(FeDiscardResult.kept);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final row = widget.row;
    final (step, total, stepName) = FirstEnrollmentRowText.draftStep(row, l10n);
    final text = AppTypography.bodyMedium.copyWith(
      color: AppColors.textPrimary,
    );
    return EteeloCardDialog(
      titleStyle: AppTypography.serifDialogTitle,
      eyebrow: l10n.asstModeDraft,
      uppercaseEyebrow: false,
      title: l10n.feDiscardDraftTitle,
      titleMaxLines: 2,
      leading: const AssistantPulseRing(
        color: AppColors.error,
        delay: AppMotion.alertRingDelay,
        borderRadius: AppRadius.brMd,
        child: AssistantLeaveBadge(
          icon: Icons.error_outline_rounded,
          ink: AppColors.error,
        ),
      ),
      onClose: _keep,
      onSubmit: _keep,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.feDiscardDraftLead, style: text),
          const SizedBox(height: AppSpacing.md),
          AssistantLeaveSummaryCard(
            summary: AssistantLeaveSummary(
              initials: _initials(row),
              name: feStudentName(row),
              detail: l10n.feDiscardDraftStopped(
                FirstEnrollmentRowText.classroom(row, l10n),
                step,
                total,
                stepName.toLowerCase(),
              ),
              savedAt: '',
            ),
            pill: l10n.feDossierDraft,
            ink: AppColors.bleuArdoise,
          ),
          const SizedBox(height: AppSpacing.md),
          AssistantLeaveLine(
            icon: Icons.people_outline_rounded,
            tint: AppColors.bleuArdoise,
            child: Text(l10n.feDiscardDraftNoCharge, style: text),
          ),
          if (_failed)
            AssistantLeaveLine(
              icon: Icons.error_outline_rounded,
              tint: AppColors.error,
              child: Text(
                l10n.feDiscardDraftFailed,
                style: text.copyWith(color: AppColors.error),
              ),
            ),
        ],
      ),
      actions: [
        EteeloButton.dangerOutline(
          label: l10n.feDiscardDraftAction,
          icon: Icons.delete_outline_rounded,
          isLoading: _busy,
          onPressed: _busy ? null : _discard,
          fullWidth: false,
        ),
        EteeloButton.primary(
          label: l10n.feDiscardDraftKeep,
          icon: Icons.edit_outlined,
          onPressed: _busy ? null : _keep,
          fullWidth: false,
        ),
      ],
    );
  }

  /// « KL » : l'initiale du nom et celle du post-nom (img23).
  static String _initials(FirstEnrollmentRow row) {
    final parts = [
      row.lastName,
      row.surname,
      row.firstName,
    ].map((p) => p.trim()).where((p) => p.isNotEmpty).take(2);
    return parts.map((p) => p.characters.first.toUpperCase()).join();
  }
}
