import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_adaptive_dialog.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_dialog_body.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_write.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fee_editor_cubit.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fee_editor_state.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/editor/fee_editor_form.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/editor/fee_editor_header.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/fin_fees_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que la fenêtre rend à la page après un succès (M6).
class FeeEditorResult {
  final FeeEditorMode mode;
  final bool deleted;
  final String feeName;
  final String? levelName;
  final FeeWriteOutcome outcome;

  const FeeEditorResult({
    required this.mode,
    required this.deleted,
    required this.feeName,
    required this.levelName,
    required this.outcome,
  });
}

/// Ouvre la fenêtre d'un frais au mouvement des popins (M4) : la carte monte
/// et grandit, la page se floute, barre latérale comprise. Plein écran sous
/// 760 de large ; le clavier est absorbé par [EteeloDialogBody]. Toucher à
/// côté ne ferme jamais ; Échap ferme tant que rien n'a été saisi.
Future<FeeEditorResult?> showFeeEditor(
  BuildContext context, {
  required FeeEditorCubit Function() create,
  required bool canDelete,
}) => etShowPopin<FeeEditorResult>(
  context,
  (_) => BlocProvider(
    create: (_) => create(),
    child: FeeEditorDialog(canDelete: canDelete),
  ),
  blurred: true,
  overShell: true,
  barrierDismissible: false,
);

class FeeEditorDialog extends StatefulWidget {
  final bool canDelete;

  const FeeEditorDialog({super.key, required this.canDelete});

  @override
  State<FeeEditorDialog> createState() => _FeeEditorDialogState();
}

class _FeeEditorDialogState extends State<FeeEditorDialog> {
  /// La fenêtre telle qu'ouverte, pour reconnaître une saisie en cours.
  late final FeeEditorState _opened;

  @override
  void initState() {
    super.initState();
    _opened = context.read<FeeEditorCubit>().state;
  }

  /// Échap : comme la croix, sauf qu'une saisie en cours (ou un envoi) la
  /// retient — un appui de trop ne doit rien perdre.
  void _onEscape() {
    final s = context.read<FeeEditorCubit>().state;
    if (s.busy || s.editedSince(_opened)) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<FeeEditorCubit>();
    final request = cubit.request;
    final levelId = request.levelId;
    final levelName = levelId == null ? null : request.data.levelName(levelId);
    final mode = cubit.state.mode;
    final (eyebrow, action) = switch (mode) {
      FeeEditorMode.create => (
        l10n.finFeesEditorNewEyebrow(
          request.data.year.name.replaceAll('-', '–'),
        ),
        l10n.finFeesEditorCreate,
      ),
      FeeEditorMode.edit => (
        l10n.finFeesEditorEditEyebrow(levelName ?? ''),
        l10n.finFeesEditorSave,
      ),
      FeeEditorMode.addToLevel => (
        l10n.finFeesEditorAddEyebrow(levelName ?? ''),
        l10n.finFeesEditorAdd,
      ),
    };
    return BlocListener<FeeEditorCubit, FeeEditorState>(
      listenWhen: (a, b) => a.status != b.status,
      listener: (context, s) {
        final outcome = s.outcome;
        final done =
            s.status == FeeEditorStatus.saved ||
            s.status == FeeEditorStatus.deleted;
        if (!done || outcome == null) return;
        Navigator.of(context).pop(
          FeeEditorResult(
            mode: s.mode,
            deleted: s.status == FeeEditorStatus.deleted,
            feeName: s.name.trim().isEmpty
                ? request.item?.name ?? ''
                : s.name.trim(),
            levelName: levelName,
            outcome: outcome,
          ),
        );
      },
      child: CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): _onEscape},
        child: Focus(
          autofocus: true,
          child: EteeloAdaptiveDialog(
            maxWidth: AppDimensions.finFeesEditorMaxWidth,
            backgroundColor: AppColors.finCollectPopinBody,
            clipBehavior: Clip.antiAlias,
            child: EteeloDialogBody(
              header: FeeEditorHeader(
                eyebrow: eyebrow,
                title: request.item?.name ?? l10n.finFeesNewFee,
                create: mode != FeeEditorMode.edit,
                currency: request.item?.currency,
                onClose: () => Navigator.of(context).pop(),
              ),
              bodyPadding: const EdgeInsets.all(AppSpacing.lg),
              minPinnedHeight: AppDimensions.finFeesEditorMinPinned,
              body: FeeEditorForm(canDelete: widget.canDelete),
              footer: [
                const Divider(height: 1, color: AppColors.finBillCardBorder),
                _Footer(action: action),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  final String action;

  const _Footer({required this.action});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<FeeEditorCubit, FeeEditorState>(
      buildWhen: (a, b) => a.busy != b.busy || a.status != b.status,
      builder: (context, s) => Container(
        width: double.infinity,
        color: AppColors.surfaceRaised,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppDimensions.finFeesMarkerGap,
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            final cancel = FinFeesButton(
              label: l10n.finFeesEditorCancel,
              height: AppDimensions.finFeesEditorButton,
              onPressed: s.busy ? null : () => Navigator.of(context).pop(),
            );
            // Au poste, la densité tassait ce bouton sous la hauteur de son voisin.
            final save = Theme(
              data: Theme.of(
                context,
              ).copyWith(visualDensity: VisualDensity.standard),
              child: EteeloButton.primary(
                label: action,
                icon: Icons.check_rounded,
                fullWidth: false,
                isLoading: s.status == FeeEditorStatus.saving,
                onPressed: s.busy
                    ? null
                    : () => context.read<FeeEditorCubit>().save(),
              ),
            );
            // Au téléphone, les deux boutons remplissent le pied (maquette) ;
            // un texte agrandi les laisse passer à la ligne.
            if (box.maxWidth < AppBreakpoints.phoneNarrowMax &&
                MediaQuery.textScalerOf(context).scale(1) <= 1.15) {
              return Row(
                children: [
                  Expanded(child: cancel),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(flex: 2, child: save),
                ],
              );
            }
            return Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [cancel, save],
            );
          },
        ),
      ),
    );
  }
}
