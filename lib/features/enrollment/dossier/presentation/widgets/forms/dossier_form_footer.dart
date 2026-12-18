import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/et_feedback.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_state.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_cubit.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_edit_texts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_look.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/forms/dossier_save_buttons.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le pied d'une section ouverte : la consigne (« Les autres sections
/// restent consultables. » / « Toutes les sections s'enregistrent
/// ensemble… ») ou le message rouge qui tremble (M3, `role="alert"`), puis
/// « Annuler » · « Enregistrer » en mode « une section » — sauf quand la
/// barre basse les porte déjà ([buttons] faux).
class DossierFormFooter extends StatelessWidget {
  final DossierSection section;
  final bool buttons;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  const DossierFormFooter({
    super.key,
    required this.section,
    required this.buttons,
    required this.onCancel,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<DossierEditCubit, DossierEditState>(
      buildWhen: (a, b) =>
          a.all != b.all ||
          a.status != b.status ||
          a.error != b.error ||
          a.attempt != b.attempt,
      builder: (context, state) {
        final error = state.error?.section == section ? state.error : null;
        final note = error == null
            ? Text(
                state.all ? l10n.pdEditAllTogether : l10n.pdEditOthersReadable,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              )
            : _ErrorNote(
                text: DossierEditTexts.error(l10n, error),
                attempt: state.attempt,
              );
        final showButtons = buttons && !state.all;
        return ColoredBox(
          color: PdTones.faint(AppColors.bleuProfond),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.md,
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              children: [
                note,
                if (showButtons)
                  DossierSaveButtons(
                    tone: section.tone,
                    saving: state.saving,
                    retry: error?.kind == DossierEditErrorKind.failed,
                    onCancel: onCancel,
                    onSave: onSave,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Le message rouge d'une section : annoncé à son arrivée, il tremble à
/// chaque refus (−5, +5, −3 ; rien en mouvement réduit).
class _ErrorNote extends StatelessWidget {
  final String text;
  final int attempt;

  const _ErrorNote({required this.text, required this.attempt});

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    container: true,
    child: EtShake(
      attempt: attempt,
      offsets: PdDim.shakeOffsets,
      duration: AppMotion.shake,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: PdDim.editGlyph,
            color: AppColors.error,
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              text,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
