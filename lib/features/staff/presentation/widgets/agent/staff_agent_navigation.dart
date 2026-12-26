import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_dossier.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_dossier_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_dossier_state.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_section_tabs.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_stepper.dart';

/// Passer d'une section à l'autre : des étapes pendant une création, des
/// onglets libres sinon.
class StaffAgentNavigation extends StatelessWidget {
  final StaffAgentState state;
  final String today;
  final ValueChanged<int> onTap;

  const StaffAgentNavigation({
    super.key,
    required this.state,
    required this.today,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (state.isCreating) return StaffStepper(state: state, onTap: onTap);
    final seesDocuments = PermissionGate.allows(context, const [
      Perm.hrDocumentRead,
    ]);
    return BlocBuilder<StaffDossierCubit, StaffDossierState>(
      buildWhen: (a, b) => a.dossier != b.dossier || a.loaded != b.loaded,
      builder: (context, dossierState) => StaffSectionTabs(
        state: state,
        onTap: onTap,
        dossier: seesDocuments && dossierState.loaded
            ? StaffDossier.of(
                kind: state.kindAt(today),
                types: dossierState.dossier.types,
                documents: dossierState.dossier.documents,
              )
            : null,
      ),
    );
  }
}

/// « 2/3 » au bout de « Diplômes & pièces » : vert quand tout y est.
class StaffDossierCount extends StatelessWidget {
  final StaffDossier dossier;

  const StaffDossierCount({super.key, required this.dossier});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs / 2,
    ),
    decoration: BoxDecoration(
      color: dossier.isComplete ? AppColors.success : AppColors.staffPartialInk,
      borderRadius: AppRadius.brPill,
    ),
    child: Text(
      '${dossier.done}/${dossier.total}',
      style: AppTypography.labelSmall.copyWith(
        color: AppColors.textOnDark,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
