import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/status/sync_status_cubit.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';

/// L'envoi part-il maintenant ? Hors de la coquille (tests), oui.
bool sendsNow(BuildContext context) {
  try {
    final status = context.read<SyncStatusCubit>().state.status;
    return status != SyncStatus.offline &&
        status != SyncStatus.authRequired &&
        status != SyncStatus.accessRevoked;
  } on ProviderNotFoundException {
    return true;
  }
}
