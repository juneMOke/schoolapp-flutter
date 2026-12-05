import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/layout/leading_trailing_row.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_state.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_format.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_table.dart';
import 'package:school_app_flutter/features/resultats/presentation/helpers/resultats_support.dart';
import 'package:school_app_flutter/features/resultats/presentation/widgets/states/resultats_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La zone de résultats du palmarès : invite, squelette, vide, erreur, ou le
/// tableau sous son bandeau (effectif, maximum, parties, impression).
class PalmaresZone extends StatelessWidget {
  final VoidCallback onChangeClass;

  const PalmaresZone({super.key, required this.onChangeClass});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<PalmaresCubit>();
    return BlocBuilder<PalmaresCubit, PalmaresState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.palmares != current.palmares ||
          previous.documentBusy != current.documentBusy,
      builder: (context, state) => switch (state.status) {
        PalmaresStatus.idle => EteeloEmptyResult(
          medallionIcon: Icons.emoji_events_outlined,
          label: l10n.palmaresIdleTitle,
          description: l10n.palmaresIdleDescription,
          fullWidthCard: true,
        ),
        PalmaresStatus.loading => const EteeloListSkeleton(
          rowCount: AppDimensions.palmaresSkeletonRows,
        ),
        PalmaresStatus.noGrid => _empty(
          l10n,
          l10n.palmaresNoGridTitle,
          l10n.palmaresNoGridDescription,
          Icons.grid_off_outlined,
        ),
        PalmaresStatus.failure => ResultatsResultsErrorState(
          type: state.errorType,
          incidentCode: state.incidentCode,
          onRetry: cubit.retry,
          onReconnect: () =>
              context.read<AuthBloc>().add(const AuthLogoutRequested()),
          onContactAdmin: resultatsContactSupport,
        ),
        PalmaresStatus.ready => _ready(context, l10n, state),
      },
    );
  }

  Widget _empty(
    AppLocalizations l10n,
    String title,
    String description,
    IconData icon,
  ) => EteeloEmptyResult(
    medallionIcon: icon,
    label: title,
    description: description,
    primaryAction: EteeloButton.secondary(
      label: l10n.palmaresChangeClass,
      fullWidth: false,
      onPressed: onChangeClass,
    ),
    fullWidthCard: true,
  );

  Widget _ready(
    BuildContext context,
    AppLocalizations l10n,
    PalmaresState state,
  ) {
    final palmares = state.palmares!;
    if (palmares.eleves.isEmpty) {
      return _empty(
        l10n,
        l10n.palmaresEmptyTitle,
        l10n.palmaresEmptyDescription,
        Icons.groups_outlined,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LeadingTrailingRow(
          gap: AppSpacing.md,
          leading: _Heading(palmares: palmares),
          trailing: EteeloButton.primary(
            label: l10n.palmaresPrint,
            icon: Icons.print_outlined,
            fullWidth: false,
            isLoading: state.documentBusy,
            onPressed: context.read<PalmaresCubit>().requestPdf,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        PalmaresTable(palmares: palmares),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  final Palmares palmares;

  const _Heading({required this.palmares});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final entete = palmares.entete;
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          [
            entete.classe,
            entete.porteeLibelle,
            entete.anneeScolaire,
          ].where((part) => part.isNotEmpty).join(' · '),
          style: AppTypography.titleSmall.copyWith(
            color: AppColors.bleuProfond,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '${l10n.palmaresSummary(entete.effectif, entete.classes)} · '
          '${l10n.palmaresMaxTotal(PalmaresFormat.score(palmares.maxTotal))}',
          style: muted,
        ),
        // Les parties nomment leurs branches : l'en-tête du tableau n'en porte
        // que l'abrégé.
        for (final partie in palmares.parties)
          if (partie.libelle.isNotEmpty && partie.branches.isNotEmpty)
            Text(
              l10n.palmaresPartLine(
                partie.libelle,
                partie.branches.map((b) => b.libelleCourt).join(', '),
              ),
              style: muted,
            ),
      ],
    );
  }
}
