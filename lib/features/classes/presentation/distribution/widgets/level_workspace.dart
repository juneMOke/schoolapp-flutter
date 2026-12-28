import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/results/results_sticky.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/session_write_gate.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/board/level_distribution_filter.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/bloc/class_distribution_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/level_gestures.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/student_focus.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/class_column.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/class_columns.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/distribution_preview.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/distribution_states.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/level_banner.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/level_toolbar.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/student_drop.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/to_distribute_card.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/unplaced_tray.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'espace d'un niveau : répartir, puis ajuster.
class LevelWorkspace extends StatefulWidget {
  final BoardLevel level;
  final CycleFamily family;
  final String yearId;

  /// La classe demandée par l'adresse : la page s'y rend.
  final String? classId;
  final String query;
  final ValueChanged<String> onQuery;
  final VoidCallback onBack;
  final bool complete;

  const LevelWorkspace({
    super.key,
    required this.level,
    required this.family,
    required this.yearId,
    required this.query,
    required this.onQuery,
    required this.onBack,
    this.classId,
    this.complete = true,
  });

  @override
  State<LevelWorkspace> createState() => _LevelWorkspaceState();
}

class _LevelWorkspaceState extends State<LevelWorkspace> {
  final _target = GlobalKey();
  final _focus = StudentFocus();
  bool _showSuspended = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _reach();
    });
  }

  @override
  void didUpdateWidget(LevelWorkspace old) {
    super.didUpdateWidget(old);
    if (old.classId != widget.classId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _reach();
      });
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  /// En haut de page, ou à la classe demandée.
  void _reach() {
    final target = _target.currentContext;
    if (widget.classId != null && target != null) {
      unawaited(
        Scrollable.ensureVisible(
          target,
          duration: etDuration(context, AppMotion.layout),
          alignment: _reachAlignment,
        ),
      );
    } else if (Scrollable.maybeOf(context) case final scrollable?) {
      scrollable.position.jumpTo(0);
    }
  }

  static const _reachAlignment = 0.15;

  @override
  Widget build(BuildContext context) => PermissionAware(
    builder: (context) => SessionWriteGate.builder(
      builder: (context, _) =>
          BlocBuilder<ClassDistributionCubit, ClassDistributionState>(
            builder: _content,
          ),
    ),
  );

  Widget _content(BuildContext context, ClassDistributionState state) {
    final level = widget.level;
    final l10n = AppLocalizations.of(context)!;
    final gestures = LevelGestures(
      context,
      yearId: widget.yearId,
      levelId: level.id,
      focus: _focus,
    );
    final plan = state.plan;
    final showsPreview =
        plan?.kind == MovementKind.distribution && plan?.levelId == level.id;
    final banner = LevelBanner(
      level: level,
      family: widget.family,
      complete: widget.complete,
      onBack: widget.onBack,
    );
    if (level.classes.isEmpty) {
      return _stack([
        banner,
        DistributionEmptyState(
          title: l10n.clsRepNoClassTitle,
          text: l10n.clsRepNoClassText,
        ),
      ]);
    }
    if (!level.hasStudents) {
      return _stack([
        banner,
        DistributionEmptyState(
          title: l10n.clsRepNoStudentTitle,
          text: l10n.clsRepNoStudentText,
        ),
      ]);
    }
    if (widget.complete &&
        level.distribution == LevelDistribution.toDistribute) {
      return _stack([
        banner,
        if (plan != null && showsPreview)
          DistributionPreview(
            level: level,
            family: widget.family,
            plan: plan,
            changed: state.planChanged,
            busy: state.isBusy,
            onCancel: gestures.cancelPlan,
            onApply: gestures.applyPlan,
          )
        else
          ToDistributeCard(
            level: level,
            family: widget.family,
            computing: state.isComputing,
            onPreview: gestures.preview,
          ),
      ]);
    }
    return _adjust(context, state, gestures, banner);
  }

  Widget _adjust(
    BuildContext context,
    ClassDistributionState state,
    LevelGestures gestures,
    Widget banner,
  ) {
    final level = widget.level;
    final size = MediaQuery.sizeOf(context);
    final narrow = size.width < AppBreakpoints.detailCompactMax;
    final draggable = !narrow && widget.complete && gestures.canAssign;
    final toolbar = LevelToolbar(
      level: level,
      gestures: gestures,
      query: widget.query,
      onQuery: widget.onQuery,
      showSuspended: _showSuspended,
      onShowSuspended: (value) => setState(() => _showSuspended = value),
      busy: state.isBusy,
      complete: widget.complete,
    );
    final content = StudentDropArea(
      child: _stack([
        if (level.unplaced.isNotEmpty)
          UnplacedTray(
            level: level,
            gestures: gestures,
            query: widget.query,
            draggable: draggable,
            busy: state.isBusy,
          ),
        ClassColumns(
          children: [
            for (final (i, c) in level.classes.indexed)
              EtRiseIn(
                key: c.id == widget.classId ? _target : ValueKey(c.id),
                delay: AppMotion.lineStagger * i,
                child: ClassColumn(
                  level: level,
                  classroom: c,
                  family: widget.family,
                  gestures: gestures,
                  query: widget.query,
                  showSuspended: _showSuspended,
                  draggable: draggable,
                  busy: state.isBusy,
                  highlighted: c.id == widget.classId,
                  moved: state.moved,
                  flashId: state.movedId,
                  complete: widget.complete,
                ),
              ),
          ],
        ),
      ]),
    );
    // Au téléphone ou en paysage bas, la barre collée mangerait la liste.
    if (narrow || size.height < AppBreakpoints.bannerCompactMaxHeight) {
      return _stack([banner, toolbar, content]);
    }
    return _stack([
      banner,
      ResultsStickyFrame(
        sticky: toolbar,
        builder: (context, slot) => _stack([slot, content]),
      ),
    ]);
  }

  Widget _stack(List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.lg,
    children: children,
  );
}
