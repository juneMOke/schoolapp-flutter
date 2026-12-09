import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_download_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Télécharger la classe » : garde d'avance les bulletins de l'étape sur la
/// tablette. Disparaît quand ils y sont tous.
class BulletinsDownloadButton extends StatelessWidget {
  final bool fullWidth;

  const BulletinsDownloadButton({super.key, this.fullWidth = false});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<BulletinsDownloadCubit, BulletinsDownloadState>(
        builder: (context, state) {
          if (state.complete && !state.running) {
            return const SizedBox.shrink();
          }
          return EteeloButton.secondary(
            label: AppLocalizations.of(context)!.bulletinsDownloadClass,
            icon: Icons.download_for_offline_outlined,
            fullWidth: fullWidth,
            isLoading: state.running,
            onPressed: state.running || state.total == 0
                ? null
                : context.read<BulletinsDownloadCubit>().download,
          );
        },
      );
}

/// « 12 / 41 bulletins sur la tablette », sous le titre de la liste.
class BulletinsHeldLine extends StatelessWidget {
  const BulletinsHeldLine({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<BulletinsDownloadCubit, BulletinsDownloadState>(
        builder: (context, state) {
          if (state.total == 0) return const SizedBox.shrink();
          final l10n = AppLocalizations.of(context)!;
          return Text(
            state.complete
                ? l10n.bulletinsHeldAll
                : l10n.bulletinsHeldSummary(state.held, state.total),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          );
        },
      );
}
