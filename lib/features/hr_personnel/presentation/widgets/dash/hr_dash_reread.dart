import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/components/status/sync_status_cubit.dart';
import 'package:school_app_flutter/core/components/status/sync_status_state.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/bloc/dashboard/hr_staff_members_cubit.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/bloc/dashboard/hr_staff_stats_cubit.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/bloc/hr_personnel_cubit.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/bloc/hr_personnel_state.dart';

/// Relit les chiffres et la liste, sans fantômes, dès que le serveur a pu
/// changer ou redevenir joignable : le fichier de la tablette a bougé, le
/// réseau revient, une synchronisation s'achève.
///
/// Ces signaux arrivent souvent ensemble : pendant une lecture, tous ceux qui
/// tombent n'en demandent qu'une de plus.
class HrDashReread extends StatefulWidget {
  final Widget child;

  const HrDashReread({super.key, required this.child});

  @override
  State<HrDashReread> createState() => _HrDashRereadState();
}

class _HrDashRereadState extends State<HrDashReread> {
  bool _reading = false;
  bool _again = false;

  Future<void> _reread() async {
    if (_reading) {
      _again = true;
      return;
    }
    _reading = true;
    final stats = context.read<HrStaffStatsCubit>();
    final members = context.read<HrStaffMembersCubit>();
    try {
      do {
        _again = false;
        await Future.wait([stats.load(), members.reload()]);
      } while (_again && mounted);
    } finally {
      _reading = false;
    }
  }

  static bool _fileChanged(HrPersonnelState before, HrPersonnelState after) =>
      before.status == HrPersonnelStatus.ready &&
      after.status == HrPersonnelStatus.ready &&
      before.snapshot != after.snapshot;

  /// On quitte « hors ligne » ou « envoi en cours » — sauf pour retomber hors
  /// ligne, où il n'y a rien à relire.
  static bool _serverBack(SyncStatusState before, SyncStatusState after) =>
      before.status != after.status &&
      after.status != SyncStatus.offline &&
      (before.status == SyncStatus.offline ||
          before.status == SyncStatus.syncing);

  @override
  Widget build(BuildContext context) {
    final onFile = BlocListener<HrPersonnelCubit, HrPersonnelState>(
      listenWhen: _fileChanged,
      listener: (_, _) => unawaited(_reread()),
      child: widget.child,
    );
    final sync = context.read<SyncStatusCubit?>();
    if (sync == null) return onFile;
    return BlocListener<SyncStatusCubit, SyncStatusState>(
      bloc: sync,
      listenWhen: _serverBack,
      listener: (_, _) => unawaited(_reread()),
      child: onFile,
    );
  }
}
