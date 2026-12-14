import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/dashboard_v2/enrollment_overview_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_points.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/to_process/ins_tdb_to_process_panel.dart';

/// L'onglet Vue d'ensemble, sous le bandeau : B · À traiter, puis
/// l'effectif par classe et le rythme (lots suivants). Rien tant que la
/// vue d'ensemble n'est pas lue : le haut de page porte déjà le squelette
/// ou l'erreur.
class InsTdbOverviewTab extends StatelessWidget {
  final bool compact;
  final ValueChanged<InsTdbTarget> onOpen;

  const InsTdbOverviewTab({
    super.key,
    required this.compact,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EnrollmentOverviewCubit, EnrollmentOverviewState>(
      buildWhen: (p, c) =>
          p.overview != c.overview || p.deviceDrafts != c.deviceDrafts,
      builder: (context, state) {
        final overview = state.overview;
        if (overview == null) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InsTdbToProcessPanel(
              toProcess: overview.toProcess,
              drafts: state.deviceDrafts,
              compact: compact,
              onOpen: onOpen,
            ),
            const SizedBox(height: AppSpacing.sectionGap),
          ],
        );
      },
    );
  }
}
