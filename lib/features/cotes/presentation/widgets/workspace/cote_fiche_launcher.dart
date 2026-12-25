import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_bloc.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_state.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_save_cubit.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_step_board.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/workspace/cote_fiche_dialog.dart';

/// La fiche centralisatrice (I10) : elle lit les résultats,
/// `academics.result.read`.
bool coteFichesAllowed(BuildContext context) =>
    PermissionGate.allows(context, const [Perm.academicsResultRead]);

/// La case en cours s'écrit, la file part, puis la fenêtre s'ouvre : une
/// fiche remplie doit porter les dernières notes. Ce qui n'a pas pu partir
/// (hors ligne, refus) est signalé dans la fenêtre.
Future<void> openCoteFiches(BuildContext context, {CoteStep? step}) async {
  final bloc = context.read<CoteSaisieBloc>();
  final save = context.read<CoteSaveCubit>();
  FocusManager.instance.primaryFocus?.unfocus();
  await Future<void>.microtask(() {});
  await bloc.settled();
  if (!save.isClosed) await save.flushNow();
  if (!context.mounted) return;
  final state = bloc.state;
  final classroomId = bloc.classroomId;
  if (state is! CoteSaisieReady || classroomId == null) return;
  await showCoteFicheDialog(
    context,
    classroomId: classroomId,
    classe: state.classe,
    step: step,
    unsent: switch (save.state) {
      CoteSaveOffline() || CoteSaveFailed() || CoteSaving() => true,
      _ => false,
    },
  );
}
