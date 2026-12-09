import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_state.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/bulletins_list_section.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/bulletins_steps_section.dart';
import 'package:school_app_flutter/features/resultats/presentation/helpers/resultats_support.dart';
import 'package:school_app_flutter/features/resultats/presentation/widgets/states/resultats_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Sous la carte de sélection : l'invite, le squelette, l'erreur, ou les
/// étapes de la classe suivies de leurs bulletins scellés.
class BulletinsZone extends StatelessWidget {
  final String classe;
  final int effectif;
  final VoidCallback onChangeClass;

  const BulletinsZone({
    super.key,
    required this.classe,
    required this.effectif,
    required this.onChangeClass,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<BulletinsCubit>();
    return BlocBuilder<BulletinsCubit, BulletinsState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.unites != current.unites ||
          previous.selectedId != current.selectedId,
      builder: (context, state) => switch (state.status) {
        BulletinsStatus.idle => EteeloEmptyResult(
          medallionIcon: Icons.description_outlined,
          label: l10n.bulletinsIdleTitle,
          description: l10n.bulletinsIdleDescription,
          fullWidthCard: true,
        ),
        BulletinsStatus.loading => const EteeloListSkeleton(
          rowCount: AppDimensions.bulletinsSkeletonRows,
        ),
        BulletinsStatus.failure => ResultatsResultsErrorState(
          type: state.errorType,
          incidentCode: state.incidentCode,
          onRetry: cubit.reload,
          onReconnect: () =>
              context.read<AuthBloc>().add(const AuthLogoutRequested()),
          onContactAdmin: resultatsContactSupport,
        ),
        BulletinsStatus.ready when state.unites.isEmpty => EteeloEmptyResult(
          medallionIcon: Icons.event_busy_outlined,
          label: l10n.bulletinsNoUnitsTitle,
          description: l10n.bulletinsNoUnitsDescription,
          primaryAction: EteeloButton.secondary(
            label: l10n.bulletinsChangeClass,
            fullWidth: false,
            onPressed: onChangeClass,
          ),
          fullWidthCard: true,
        ),
        BulletinsStatus.ready => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BulletinsStepsSection(
              unites: state.unites,
              selectedId: state.selectedId,
              effectif: effectif,
              classe: classe,
              onSelect: cubit.select,
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            const BulletinsListSection(),
          ],
        ),
      },
    );
  }
}
