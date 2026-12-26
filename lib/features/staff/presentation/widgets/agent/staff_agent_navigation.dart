import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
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
    final seesDocuments = PermissionGate.allows(context, const [
      Perm.hrDocumentRead,
    ]);
    // Une création compte ses pièces une fois le contrat choisi : avant, on
    // ne sait pas lesquelles il exige.
    final kind = state.kindAt(today);
    final counts =
        seesDocuments &&
        (!state.isCreating || kind != null || state.contract == null);
    return BlocBuilder<StaffDossierCubit, StaffDossierState>(
      buildWhen: (a, b) =>
          a.dossier != b.dossier ||
          a.loaded != b.loaded ||
          a.held != b.held ||
          a.unfiled != b.unfiled,
      builder: (context, dossierState) {
        final dossier = counts && dossierState.loaded
            ? StaffDossier.of(
                kind: kind,
                types: dossierState.dossier.types,
                documents: dossierState.dossier.documents,
                held: dossierState.countedHeld,
              )
            : null;
        return state.isCreating
            ? StaffStepper(state: state, onTap: onTap, dossier: dossier)
            : StaffSectionTabs(state: state, onTap: onTap, dossier: dossier);
      },
    );
  }
}
