import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/banner/results_banner_controls.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/classes/domain/entities/offline/offline_classroom.dart';
import 'package:school_app_flutter/features/classes/presentation/widgets/classes_list_models.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce qu'une page ajoute à la pastille d'une classe.
typedef ResultsClassMark = ({String? detail, IconData? badge});

/// Le choix de la classe dans le bandeau des pages Résultats : Cycle, Niveau,
/// puis une pastille par classe. Changer de cycle ou de niveau ouvre sa
/// première classe : le bandeau ne nomme jamais une classe d'un autre niveau.
/// [compact] : une ligne « 7e A · 7ème · Changer » qui se déplie.
class ResultsClassScope extends StatefulWidget {
  final List<ClassesListCycleOption> cycleOptions;
  final String? classroomId;
  final ValueChanged<OfflineClassroom> onClassroom;
  final ResultsClassMark? Function(OfflineClassroom classroom)? markOf;
  final bool compact;

  const ResultsClassScope({
    super.key,
    required this.cycleOptions,
    required this.classroomId,
    required this.onClassroom,
    this.markOf,
    this.compact = false,
  });

  @override
  State<ResultsClassScope> createState() => _ResultsClassScopeState();
}

class _ResultsClassScopeState extends State<ResultsClassScope> {
  bool _open = false;

  @override
  void didUpdateWidget(covariant ResultsClassScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.classroomId != widget.classroomId) _open = false;
  }

  void _openFirst(Iterable<ClassesListLevelOption> levels) {
    final room = levels.expand((l) => l.classrooms).firstOrNull;
    if (room != null && room.id != widget.classroomId) widget.onClassroom(room);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    ClassesListCycleOption? cycle;
    ClassesListLevelOption? level;
    OfflineClassroom? room;
    for (final c in widget.cycleOptions) {
      for (final l in c.levels) {
        for (final r in l.classrooms) {
          if (r.id == widget.classroomId) (cycle, level, room) = (c, l, r);
        }
      }
    }
    final cycles = ResultsBannerSelect<String>(
      semanticsLabel: l10n.schoolCycle,
      placeholder: l10n.schoolCycle,
      options: [
        for (final c in widget.cycleOptions) (value: c.id, label: c.label),
      ],
      value: cycle?.id,
      onChanged: (id) => _openFirst(
        widget.cycleOptions.where((c) => c.id == id).expand((c) => c.levels),
      ),
    );
    final levels = ResultsBannerSelect<String>(
      semanticsLabel: l10n.schoolLevelLabel,
      placeholder: l10n.schoolLevelLabel,
      options: [
        for (final l in cycle?.levels ?? const <ClassesListLevelOption>[])
          if (l.classrooms.isNotEmpty) (value: l.key, label: l.label),
      ],
      value: level?.key,
      onChanged: (key) =>
          _openFirst((cycle?.levels ?? const []).where((l) => l.key == key)),
    );
    final chips = [
      for (final r in level?.classrooms ?? const <OfflineClassroom>[])
        ResultsBannerChip(
          label: r.name,
          detail: widget.markOf?.call(r)?.detail,
          badge: widget.markOf?.call(r)?.badge,
          selected: r.id == room?.id,
          onTap: () => widget.onClassroom(r),
        ),
    ];
    if (!widget.compact) {
      Widget sized(Widget child) => ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: AppDimensions.resultsBannerSelectMin,
          maxWidth: AppDimensions.resultsBannerSelectMax,
        ),
        child: IntrinsicWidth(child: child),
      );
      return Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [sized(cycles), sized(levels), ...chips],
      );
    }
    final form = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        cycles,
        const SizedBox(height: AppSpacing.sm),
        levels,
        if (chips.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: chips,
          ),
        ],
      ],
    );
    if (room == null) return form;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ResultsBannerScopeToggle(
          label: [room.name, if (level != null) level.label].join(' · '),
          action: l10n.resultsScopeChange,
          open: _open,
          onTap: () => setState(() => _open = !_open),
        ),
        AnimatedSize(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppMotion.layout,
          curve: AppMotion.outCurve,
          alignment: Alignment.topCenter,
          child: _open
              ? Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: form,
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
