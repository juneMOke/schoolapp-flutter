import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/session_write_gate.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/presentation/board/classes_board_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/bloc/class_distribution_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/bloc/level_movements_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/distribution_author.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/student_focus.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/history_popin.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/rebalance_popin.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/transfer_popin.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/entities/suspension_candidate.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/entities/suspension_target.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/usecases/enrollment_suspension_use_cases.dart';
import 'package:school_app_flutter/features/enrollment_suspension/presentation/suspension_flow.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les gestes offerts sur un niveau ouvert. Un droit qui manque ne cache pas
/// le bouton : l'appui dit pourquoi rien ne part.
class LevelGestures {
  final BuildContext context;
  final String yearId;
  final String levelId;
  final StudentFocus focus;

  const LevelGestures(
    this.context, {
    required this.yearId,
    required this.levelId,
    required this.focus,
  });

  AppLocalizations get _l10n => AppLocalizations.of(context)!;
  ClassDistributionCubit get _cubit => context.read<ClassDistributionCubit>();

  /// Le glisser ne s'offre qu'à qui peut déposer.
  bool get canAssign =>
      !SessionWriteGate.blocksWritesOf(context) &&
      PermissionGate.allowsAccess(context, kClassroomAssignAccess);

  bool _may(ModuleAccess access, String denied) {
    if (SessionWriteGate.blocksWritesOf(context)) {
      AppSnackBar.showWarning(context, _l10n.clsRepDeniedReadOnly);
      return false;
    }
    if (!PermissionGate.allowsAccess(context, access)) {
      AppSnackBar.showWarning(context, denied);
      return false;
    }
    return true;
  }

  bool _mayAssign() => _may(kClassroomAssignAccess, _l10n.clsRepDeniedAssign);

  bool _maySuspend() =>
      _may(kEnrollmentSuspendAccess, _l10n.clsRepDeniedSuspend);

  BoardLevel? _current(ClassesBoardCubit board) =>
      board.state.board?.level(levelId);

  void preview() {
    if (!_mayAssign()) return;
    final board = context.read<ClassesBoardCubit>();
    unawaited(
      _cubit.preview(
        () => _current(board),
        wait: etReduceMotion(context) ? Duration.zero : AppMotion.spinnerCycle,
      ),
    );
  }

  void cancelPlan() => _cubit.closePlan();

  void applyPlan() {
    if (!_mayAssign()) return;
    unawaited(
      _cubit.applyPlan(yearId: yearId, author: distributionAuthor(context)),
    );
  }

  void placeAll() {
    if (!_mayAssign()) return;
    unawaited(
      _cubit.placeAll(
        yearId: yearId,
        levelId: levelId,
        author: distributionAuthor(context),
      ),
    );
  }

  void move(BoardStudent student, {required String? from, required String to}) {
    if (!_mayAssign()) return;
    unawaited(_move(student, from: from, to: to));
  }

  Future<bool> _move(
    BoardStudent student, {
    required String? from,
    required String to,
  }) => _cubit.move(
    yearId: yearId,
    levelId: levelId,
    studentId: student.id,
    from: from,
    to: to,
    author: distributionAuthor(context),
  );

  /// Choisir la classe d'un élève : transfert, ou placement si [from] est nul.
  /// Au clavier, son voisin dans [shown] reprend ensuite le focus.
  Future<void> pick(
    BoardStudent student, {
    required String? from,
    required List<String> shown,
  }) async {
    if (student.isSuspended) {
      AppSnackBar.showWarning(context, _l10n.clsRepTransferSuspended);
      return;
    }
    if (!_mayAssign()) return;
    final byKeyboard = focus.has(student.id);
    final to = await _open<String>(
      TransferPopin(levelId: levelId, studentId: student.id, from: from),
    );
    if (to == null || !context.mounted || !_mayAssign()) return;
    final moved = await _move(student, from: from, to: to);
    if (!moved || !byKeyboard || !context.mounted) return;
    final next = StudentFocus.neighbour(shown, student.id);
    if (next != null) focus.of(next).requestFocus();
  }

  Future<void> rebalance() async {
    if (!_mayAssign()) return;
    final level = _current(context.read<ClassesBoardCubit>());
    if (level == null) return;
    final cubit = _cubit..openRebalance(level);
    await _open<void>(RebalancePopin(levelId: levelId, onApply: applyPlan));
    cubit.closePlan();
  }

  Future<void> history() => _open<void>(HistoryPopin(levelId: levelId));

  Future<T?> _open<T>(Widget popin) => showKubaPopin<T>(
    context,
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: context.read<ClassesBoardCubit>()),
        BlocProvider.value(value: _cubit),
        BlocProvider.value(value: context.read<LevelMovementsCubit>()),
      ],
      child: popin,
    ),
  );

  Future<void> suspend(BoardStudent student, BoardClass classroom) async {
    if (!_maySuspend()) return;
    final candidate = await _candidate(student, classroom);
    if (candidate == null || !context.mounted) return;
    await SuspensionFlow.suspend(context, [
      candidate,
    ], doneMessage: (l10n, count) => l10n.suspensionDoneClasses(count));
  }

  Future<void> reactivate(BoardStudent student, BoardClass classroom) async {
    if (!_maySuspend()) return;
    final candidate = await _candidate(student, classroom);
    if (candidate == null || !context.mounted) return;
    await SuspensionFlow.reactivate(context, [candidate]);
  }

  Future<SuspensionCandidate?> _candidate(
    BoardStudent student,
    BoardClass classroom,
  ) async {
    final target = student.enrollmentId == null
        ? (await getIt<ResolveSuspensionTargetUseCase>()(
            studentId: student.id,
            academicYearId: yearId,
          )).fold((_) => null, (target) => target)
        : SuspensionTarget(
            enrollmentId: student.enrollmentId!,
            studentId: student.id,
            academicYearId: yearId,
          );
    if (!context.mounted) return null;
    if (target == null) {
      AppSnackBar.showWarning(context, _l10n.suspensionNoEnrollment);
      return null;
    }
    return SuspensionCandidate(
      target: target,
      lastName: student.lastName,
      middleName: student.surname,
      firstName: student.firstName,
      classLabel: classroom.name,
    );
  }
}
