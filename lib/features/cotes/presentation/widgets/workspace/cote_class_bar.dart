import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/workspace/cote_fiche_dialog.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_bloc.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_state.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_save_cubit.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_labels.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/workspace/cote_save_status_indicator.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La classe, sa progression sur la portée et l'état de l'enregistrement.
class CoteClassBar extends StatelessWidget {
  final String classroomName;

  const CoteClassBar({super.key, required this.classroomName});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        BlocBuilder<CoteSaisieBloc, CoteSaisieState>(
          buildWhen: (previous, current) =>
              current is CoteSaisieReady &&
              (previous is! CoteSaisieReady ||
                  previous.progress != current.progress ||
                  previous.scope != current.scope),
          builder: (context, state) {
            if (state is! CoteSaisieReady) return const SizedBox.shrink();
            return _progress(l10n, state);
          },
        ),
        Wrap(
          spacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            BlocBuilder<CoteSaveCubit, CoteSaveStatus>(
              builder: (context, status) => CoteSaveStatusIndicator(
                status: status,
                onRetry: context.read<CoteSaveCubit>().retry,
              ),
            ),
            // Les fiches lisent les résultats : `academics.result.read`.
            if (PermissionGate.allows(context, const [
              Perm.academicsResultRead,
            ]))
              EteeloButton.secondary(
                label: l10n.coteFicheAction,
                icon: Icons.print_outlined,
                fullWidth: false,
                onPressed: () => _openFiches(context),
              ),
          ],
        ),
      ],
    );
  }

  /// La case en cours s'écrit, la file part, puis la fenêtre s'ouvre : une
  /// fiche remplie doit porter les dernières notes. Ce qui n'a pas pu partir
  /// (hors ligne, refus) est signalé dans la fenêtre.
  Future<void> _openFiches(BuildContext context) async {
    final bloc = context.read<CoteSaisieBloc>();
    final save = context.read<CoteSaveCubit>();
    FocusManager.instance.primaryFocus?.unfocus();
    await Future<void>.microtask(() {});
    await bloc.settled();
    if (!save.isClosed) await save.flushNow();
    if (!context.mounted) return;
    final state = bloc.state;
    final classroomId = bloc.classroomId;
    if (state is! CoteSaisieReady || classroomId == null) return;
    await showCoteFicheDialog(
      context,
      classroomId: classroomId,
      classe: state.classe,
      unsent: switch (save.state) {
        CoteSaveOffline() || CoteSaveFailed() || CoteSaving() => true,
        _ => false,
      },
    );
  }

  Widget _progress(AppLocalizations l10n, CoteSaisieReady state) {
    final progress = state.progress;
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          l10n.coteClassBarEyebrow(classroomName).toUpperCase(),
          style: AppTypography.eyebrow.copyWith(color: AppColors.terreCuite),
        ),
        Text(
          l10n.coteClassBarSummary(
            CoteLabels.scope(l10n, state.classe, state.scope, state.columns),
            state.eleves.length,
            progress.complets,
          ),
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        SizedBox(
          width: AppDimensions.coteProgressMaxWidth,
          height: AppDimensions.coteProgressHeight,
          child: ClipRRect(
            borderRadius: AppRadius.brPill,
            child: LinearProgressIndicator(
              value: progress.cells == 0 ? 0 : progress.filled / progress.cells,
              backgroundColor: AppColors.border,
              valueColor: const AlwaysStoppedAnimation(AppColors.vertSavane),
            ),
          ),
        ),
      ],
    );
  }
}
