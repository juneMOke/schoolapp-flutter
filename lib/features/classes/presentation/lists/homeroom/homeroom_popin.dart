import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_lists_repository.dart';
import 'package:school_app_flutter/features/classes/presentation/board/classes_board_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/board_lookup.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/cubit/homeroom_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/homeroom/homeroom_choices.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le titulaire d'une classe : un enseignant de l'école, ou personne. Rend le
/// message de l'enregistrement, ou rien.
class HomeroomPopin extends StatefulWidget {
  /// La classe à l'ouverture ; la fenêtre suit ensuite la lecture courante.
  final BoardClass classroom;

  /// Redemande les classes au serveur, quand sa réponse s'est perdue.
  final VoidCallback onReread;

  const HomeroomPopin({
    super.key,
    required this.classroom,
    required this.onReread,
  });

  static Future<String?> open(
    BuildContext context,
    BoardClass classroom, {
    required VoidCallback onReread,
  }) => showKubaPopin<String>(
    context,
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: context.read<ClassesBoardCubit>()),
        BlocProvider(create: (_) => getIt<HomeroomCubit>()..load()),
      ],
      child: HomeroomPopin(classroom: classroom, onReread: onReread),
    ),
  );

  @override
  State<HomeroomPopin> createState() => _HomeroomPopinState();
}

class _HomeroomPopinState extends State<HomeroomPopin> {
  late String? _chosen = widget.classroom.teacher?.id;

  /// Une seule fermeture : la classe peut être relue pendant la sortie.
  bool _closing = false;

  BoardTeacher? _current(ClassesBoardState boards) =>
      (boards.board?.classById(widget.classroom.id) ?? widget.classroom)
          .teacher;

  /// L'enseignant en place reste proposé même s'il a quitté le fichier.
  static List<HomeroomCandidate> _candidates(
    HomeroomState state,
    BoardTeacher? current,
  ) => [
    if (current != null && !state.teachers!.any((t) => t.id == current.id))
      HomeroomCandidate(
        id: current.id,
        lastName: current.lastName,
        surname: current.surname,
        firstName: current.firstName,
      ),
    ...state.teachers!,
  ];

  void _onState(BuildContext context, HomeroomState state) {
    if (state.saved) return _close(context, _chosen);
    if (state.unsure || state.gone) widget.onReread();
  }

  /// La réponse s'était perdue, mais la classe relue porte bien ce choix.
  void _onBoard(BuildContext context, ClassesBoardState boards) {
    final state = context.read<HomeroomCubit>().state;
    if (state.unsure && _current(boards)?.id == state.tried) {
      _close(context, state.tried);
    }
  }

  void _close(BuildContext context, String? teacherId) {
    if (_closing) return;
    _closing = true;
    final l10n = AppLocalizations.of(context)!;
    final chosen = _candidates(
      context.read<HomeroomCubit>().state,
      _current(context.read<ClassesBoardCubit>().state),
    ).where((t) => t.id == teacherId).firstOrNull;
    Navigator.of(context).pop(
      chosen == null
          ? l10n.clsListHomeroomRemoved
          : l10n.clsListHomeroomSaved(HomeroomChoices.nameOf(chosen)),
    );
  }

  static String? _problem(AppLocalizations l10n, HomeroomState state) =>
      switch (state.saveFailure ?? state.failure) {
        null => null,
        UnauthorizedFailure() => l10n.clsListHomeroomDenied,
        NetworkFailure() => l10n.clsListHomeroomOffline,
        InvalidCredentialsFailure() => l10n.clsListErrSessionBody,
        NotFoundFailure() =>
          state.gone ? l10n.clsListHomeroomGone : l10n.clsListHomeroomReadGone,
        _ when state.saveFailure == null => l10n.clsListHomeroomReadFailed,
        UncertainOutcomeFailure() => l10n.clsListHomeroomTimeout,
        _ => l10n.clsListHomeroomFailed,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final current = _current(context.watch<ClassesBoardCubit>().state);
    return BlocListener<ClassesBoardCubit, ClassesBoardState>(
      listener: _onBoard,
      child: BlocConsumer<HomeroomCubit, HomeroomState>(
        listenWhen: (p, c) => p.saving && !c.saving,
        listener: _onState,
        builder: (context, state) {
          final cubit = context.read<HomeroomCubit>();
          final failure = state.failure;
          final ready =
              state.teachers != null &&
              !state.saving &&
              !state.saved &&
              _chosen != current?.id &&
              // Refusé pour de bon : il faut choisir quelqu'un d'autre.
              !(state.gone && state.tried == _chosen);
          return KubaPopin(
            overtitle: widget.classroom.name.toUpperCase(),
            title: l10n.clsListHomeroomTitle,
            width: AppDimensions.clsListPopinHomeroom,
            locked: state.saving,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                _content(l10n, state, current),
                if (_problem(l10n, state) case final problem?)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      problem,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ),
              ],
            ),
            actions: [
              KubaButton(
                label: l10n.clsListCancel,
                tone: KubaButtonTone.outline,
                onPressed: state.saving
                    ? null
                    : () => Navigator.of(context).pop(),
              ),
              // Un refus est voulu, un fichier absent aussi : redemander n'y
              // changerait rien.
              if (failure != null &&
                  failure is! UnauthorizedFailure &&
                  failure is! NotFoundFailure)
                KubaButton(
                  label: l10n.clsListRetry,
                  icon: Icons.refresh,
                  onPressed: cubit.load,
                )
              else
                KubaButton(
                  label: l10n.clsListHomeroomSave,
                  busy: state.saving,
                  quietWhenDisabled: true,
                  onPressed: ready
                      ? () => cubit.save(widget.classroom.id, _chosen)
                      : null,
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _content(
    AppLocalizations l10n,
    HomeroomState state,
    BoardTeacher? current,
  ) {
    if (state.teachers != null) {
      return HomeroomChoices(
        teachers: _candidates(state, current),
        chosen: _chosen,
        enabled: !state.saving,
        onChosen: (id) => setState(() => _chosen = id),
      );
    }
    return state.failure != null
        ? const SizedBox.shrink()
        : EteeloListSkeleton(
            rowCount: 4,
            semanticsLabel: l10n.clsListHomeroomLoading,
          );
  }
}
