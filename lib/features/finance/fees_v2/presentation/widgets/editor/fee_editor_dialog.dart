import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_adaptive_dialog.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_dialog_body.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_dialog_dark_header.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_write.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fee_editor_cubit.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fee_editor_state.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/editor/fee_editor_form.dart';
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

/// Ouvre la fenêtre d'un frais (M4 : la route partagée des modales, fondu).
/// Plein écran sous 760 de large ; le clavier est absorbé par
/// [EteeloDialogBody].
Future<FeeEditorResult?> showFeeEditor(
  BuildContext context, {
  required FeeEditorCubit Function() create,
  required bool canDelete,
}) => showEteeloAdaptiveDialog<FeeEditorResult>(
  context: context,
  barrierDismissible: false,
  builder: (_) => BlocProvider(
    create: (_) => create(),
    child: FeeEditorDialog(canDelete: canDelete),
  ),
);

class FeeEditorDialog extends StatelessWidget {
  final bool canDelete;

  const FeeEditorDialog({super.key, required this.canDelete});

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
        l10n.finFeesEditorNewEyebrow(request.data.year.name),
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
      child: EteeloAdaptiveDialog(
        maxWidth: AppDimensions.finFeesEditorMaxWidth,
        backgroundColor: AppColors.surfaceAlt,
        clipBehavior: Clip.antiAlias,
        child: EteeloDialogBody(
          header: EteeloDialogDarkHeader(
            eyebrow: eyebrow,
            uppercaseEyebrow: false,
            title: request.item?.name ?? l10n.finFeesNewFee,
            titleMaxLines: 2,
            onClose: () => Navigator.of(context).pop(),
            leading: _Leading(create: mode != FeeEditorMode.edit),
          ),
          bodyPadding: const EdgeInsets.all(AppSpacing.lg),
          minPinnedHeight: AppDimensions.finFeesEditorMinPinned,
          body: FeeEditorForm(canDelete: canDelete),
          footer: [
            const Divider(height: 1, color: AppColors.border),
            _Footer(action: action),
          ],
        ),
      ),
    );
  }
}

class _Leading extends StatelessWidget {
  final bool create;

  const _Leading({required this.create});

  @override
  Widget build(BuildContext context) => Container(
    width: AppDimensions.finFeesEditorLeading,
    height: AppDimensions.finFeesEditorLeading,
    decoration: BoxDecoration(
      color: create ? AppColors.terreCuite : AppColors.kubaBannerTile,
      borderRadius: AppRadius.brMd,
    ),
    child: Icon(
      create ? Icons.add_rounded : Icons.edit_outlined,
      color: AppColors.kubaBannerOn,
    ),
  );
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
        color: AppColors.surfaceRaised,
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Wrap(
          alignment: WrapAlignment.end,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            EteeloButton.secondary(
              label: l10n.finFeesEditorCancel,
              fullWidth: false,
              onPressed: s.busy ? null : () => Navigator.of(context).pop(),
            ),
            EteeloButton.primary(
              label: action,
              icon: Icons.check_rounded,
              fullWidth: false,
              isLoading: s.status == FeeEditorStatus.saving,
              onPressed: s.busy
                  ? null
                  : () => context.read<FeeEditorCubit>().save(),
            ),
          ],
        ),
      ),
    );
  }
}
