import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/components/status/sync_status_cubit.dart';
import 'package:school_app_flutter/core/components/status/sync_status_state.dart';

/// Ce qui demande le réseau (les PDF) : dit si l'appareil est en ligne, et le
/// suit. Hors de la coquille (tests d'un bloc seul), il se croit en ligne.
class HrPresenceOnline extends StatelessWidget {
  final Widget Function(BuildContext context, bool online) builder;

  const HrPresenceOnline({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    final SyncStatusCubit cubit;
    try {
      cubit = context.read<SyncStatusCubit>();
    } on ProviderNotFoundException {
      return builder(context, true);
    }
    return BlocBuilder<SyncStatusCubit, SyncStatusState>(
      bloc: cubit,
      buildWhen: (previous, current) => previous.status != current.status,
      builder: (context, sync) =>
          builder(context, sync.status != SyncStatus.offline),
    );
  }
}
