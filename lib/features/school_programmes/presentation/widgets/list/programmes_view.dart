import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_refusal.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/untreated_lesson.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/cubit/school_programmes_cubit.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/helpers/programme_labels.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_dialogs.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programmes_states.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/list/programmes_hero.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/list/programmes_table.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/list/untreated_panel.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/popins/programme_preview_popin.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/popins/redo_popin.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La page d'un niveau : le bandeau, puis ce que montre la tuile choisie.
class ProgrammesListView extends StatefulWidget {
  final SchoolProgrammesState state;
  final SchoolProgrammesCubit cubit;
  final bool online;

  const ProgrammesListView({
    super.key,
    required this.state,
    required this.cubit,
    required this.online,
  });

  @override
  State<ProgrammesListView> createState() => _ProgrammesListViewState();
}

class _ProgrammesListViewState extends State<ProgrammesListView> {
  /// La leçon dont l'accord est en route.
  String? _busyKey;

  SchoolProgrammesState get _state => widget.state;
  SchoolProgrammesCubit get _cubit => widget.cubit;

  static bool _isOutdated(Failure failure) =>
      failure is NotFoundFailure ||
      (ProgrammeRefusal.of(failure)?.outdated ?? false);

  void _preview(List<ProgrammeSummary> programmes, int index) {
    unawaited(
      showKubaPopin<void>(
        context,
        ProgrammePreviewPopin(
          overview: _state.overview,
          programmes: programmes,
          index: index,
          read: _cubit.read,
          onOpen: (p) => _cubit.openProgramme(p.id),
          onChapter: (programme, chapter) => unawaited(
            // Au-dessus de l'aperçu, le chapitre ne fait que se lire.
            ProgrammeDialogs.chapter(
              context,
              _cubit,
              programme,
              chapter,
              online: false,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _accept(UntreatedLesson lesson) async {
    setState(() => _busyKey = lesson.key);
    final failure = await _cubit.decide(lesson, UntreatedDecision.accepted);
    if (!mounted) return;
    setState(() => _busyKey = null);
    final l10n = AppLocalizations.of(context)!;
    if (failure == null) {
      AppSnackBar.showSuccess(context, l10n.opgReasonAccepted);
    } else if (_isOutdated(failure)) {
      ProgrammeDialogs.outdated(context, _cubit);
    } else {
      AppSnackBar.showError(context, ProgrammeLabels.failure(l10n, failure));
    }
  }

  Future<void> _redo(UntreatedLesson lesson) async {
    final failure = await showKubaPopin<Failure>(
      context,
      RedoPopin(
        lesson: lesson,
        send: (message) =>
            _cubit.decide(lesson, UntreatedDecision.redo, message: message),
      ),
    );
    if (failure != null && mounted) {
      ProgrammeDialogs.outdated(context, _cubit);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.lg,
    children: [
      ProgrammesHero(
        state: _state,
        onLevel: _cubit.showLevel,
        onView: _cubit.showView,
      ),
      switch (_state.load) {
        ProgrammesLoad.loading => const ProgrammesSkeleton(),
        ProgrammesLoad.failure => ProgrammesResultsErrorState(
          failure: _state.failure,
          onRetry: () => unawaited(_cubit.load()),
        ),
        ProgrammesLoad.ready => _ready(context),
      },
    ],
  );

  Widget _ready(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final overview = _state.overview;
    if (overview.programmes.isEmpty) {
      return EteeloEmptyResult(
        label: l10n.opgEmptyTitle,
        description: l10n.opgEmptyHint,
        medallionIcon: Icons.layers_outlined,
        fullWidthCard: true,
      );
    }
    final level = overview.level?.name ?? '';
    return EtStepSwitcher(
      stepKey: (_state.view, overview.levelId),
      forward: true,
      child: switch (_state.view) {
        ProgrammesView.all => _programmes(
          Icons.menu_book_outlined,
          l10n.opgListTitle(level),
          l10n,
          overview.programmes,
        ),
        ProgrammesView.late => _programmes(
          Icons.history_rounded,
          l10n.opgLateTitle(level),
          l10n,
          overview.lateOnes,
        ),
        ProgrammesView.untreated => switch (_state.untreatedLoad) {
          ProgrammesLoad.loading => const ProgrammesSkeleton(),
          ProgrammesLoad.failure => ProgrammesResultsErrorState(
            failure: _state.untreatedFailure,
            onRetry: () => unawaited(_cubit.load()),
          ),
          ProgrammesLoad.ready => _panel(
            Icons.block_rounded,
            l10n.opgUntreatedTitle(level),
            l10n.opgUntreatedHint,
            UntreatedPanel(
              lessons: _state.untreated,
              classes: overview.classes,
              busyKey: _busyKey,
              flash: _state.flash,
              onAccept: widget.online ? (l) => unawaited(_accept(l)) : null,
              onRedo: widget.online ? (l) => unawaited(_redo(l)) : null,
            ),
          ),
        },
      },
    );
  }

  Widget _programmes(
    IconData icon,
    String title,
    AppLocalizations l10n,
    List<ProgrammeSummary> programmes,
  ) => _panel(
    icon,
    title,
    l10n.opgListHint,
    programmes.isEmpty
        ? ProgrammeEmptyLine(l10n.opgNoLate)
        : ProgrammesTable(
            overview: _state.overview,
            programmes: programmes,
            onOpen: (p) => _cubit.openProgramme(p.id),
            onPreview: (i) => _preview(programmes, i),
          ),
  );

  Widget _panel(IconData icon, String title, String hint, Widget child) =>
      ResultsPanel(
        icon: icon,
        tone: AppColors.bleuArdoise,
        toneSoft: AppColors.bleuArdoiseSoft,
        title: title,
        subtitle: hint,
        child: child,
      );
}
