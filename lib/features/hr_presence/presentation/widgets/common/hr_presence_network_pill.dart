import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/components/status/sync_status_cubit.dart';
import 'package:school_app_flutter/core/components/status/sync_status_state.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/file/hr_file_network_pill.dart';

/// Le réseau et les pointages qui attendent de partir, sur les écrans RH ·
/// Présences. Rien à toucher : la pastille informe.
class HrPresenceNetworkPill extends StatelessWidget {
  /// Les pointages et gestes de jour ou de mois encore sur la tablette.
  final int pending;

  /// Parmi eux, ceux que le serveur a refusés.
  final int failed;

  const HrPresenceNetworkPill({
    super.key,
    required this.pending,
    this.failed = 0,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = _maybeCubit(context);
    if (cubit == null) return const SizedBox.shrink();
    return BlocBuilder<SyncStatusCubit, SyncStatusState>(
      bloc: cubit,
      buildWhen: (previous, current) => previous.status != current.status,
      builder: (context, sync) => HrFileNetworkPill(
        online: sync.status != SyncStatus.offline,
        pending: pending,
        failed: failed,
        selected: false,
        onTap: null,
      ),
    );
  }

  /// `null` hors de la coquille (tests d'un bloc seul).
  static SyncStatusCubit? _maybeCubit(BuildContext context) {
    try {
      return context.read<SyncStatusCubit>();
    } on ProviderNotFoundException {
      return null;
    }
  }
}
