import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_touch_density.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/geo/address_geo_catalog.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member_draft.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_ports.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_rights.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_dossier_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/pages/staff_agent_view.dart';

/// La page d'un agent, plein écran par-dessus la liste : créer, consulter,
/// modifier — une seule structure en quatre sections. Elle a son adresse
/// (`HrAgentRoutes`, création comprise) ; la liste reste montée dessous,
/// filtres et recherche intacts au retour.
class StaffAgentPage extends StatelessWidget {
  final StaffMember? member;
  final List<StaffMember> others;
  final String today;

  /// Mots d'une recherche restée vide, pour préremplir une création.
  final String prefill;

  /// L'agent a une nouvelle adresse (cf. [StaffAgentView.onAddress]).
  final ValueChanged<String>? onAddress;

  const StaffAgentPage({
    super.key,
    required this.others,
    required this.today,
    this.member,
    this.prefill = '',
    this.onAddress,
  });

  @override
  Widget build(BuildContext context) {
    final existing = member;
    final rights = StaffAgentRights(
      profile: PermissionGate.allows(context, const [Perm.hrStaffWrite]),
      payRead: PermissionGate.allows(context, const [Perm.hrPayRead]),
      payWrite: PermissionGate.allows(context, const [Perm.hrPayWrite]),
    );
    final draft = existing == null
        ? StaffMemberDraft.fromSearch(
            getIt<IdGenerator>().newId(),
            prefill,
            city: AddressGeoCatalog.defaultCity,
          )
        : StaffMemberDraft.of(existing);
    return BlocProvider<StaffDossierCubit>(
      // En création aussi : le référentiel dit les pièces exigées.
      create: (_) {
        final cubit = getIt<StaffDossierCubit>();
        unawaited(cubit.load(draft.id));
        return cubit;
      },
      child: BlocProvider<StaffAgentCubit>(
        create: (context) {
          final cubit = StaffAgentCubit(
            ports: getIt<StaffAgentPorts>(),
            others: others,
            today: today,
            member: existing,
            draft: draft,
            rights: rights,
            afterWrite: context.read<StaffDossierCubit>().releaseHeld,
            onSheetReplaced: context.read<StaffDossierCubit>().dropHeld,
          );
          unawaited(cubit.start());
          return cubit;
        },
        child: StaffTouchDensity(
          child: StaffAgentView(today: today, onAddress: onAddress),
        ),
      ),
    );
  }
}
