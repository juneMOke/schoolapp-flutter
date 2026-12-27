import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/status/sync_status_cubit.dart';
import 'package:school_app_flutter/core/components/status/sync_status_state.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';

/// Rebâtit [builder] quand le réseau change : la carte d'envoi ne dit pas la
/// même chose hors ligne. Hors de la coquille, en ligne.
class RecapOnline extends StatelessWidget {
  final Widget Function(BuildContext context, bool online) builder;

  const RecapOnline({super.key, required this.builder});

  static SyncStatusCubit? _maybeCubit(BuildContext context) {
    try {
      return context.read<SyncStatusCubit>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  /// Lecture ponctuelle, pour l'annonce d'une clôture.
  static bool now(BuildContext context) =>
      _maybeCubit(context)?.state.status != SyncStatus.offline;

  @override
  Widget build(BuildContext context) {
    final cubit = _maybeCubit(context);
    if (cubit == null) return builder(context, true);
    return BlocSelector<SyncStatusCubit, SyncStatusState, bool>(
      bloc: cubit,
      selector: (state) => state.status != SyncStatus.offline,
      builder: builder,
    );
  }
}
