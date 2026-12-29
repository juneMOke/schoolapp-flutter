import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/picker/class_chip.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_segmented.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Cycle · Niveau · Classe. Choisir un cycle ou un niveau ouvre sa première
/// classe ; un cycle sans classe le dit.
class ClassPickerRows extends StatefulWidget {
  final List<TimetableClassOption> options;
  final List<TimetableCycle> cycles;
  final String? selectedId;
  final bool canWrite;
  final ValueChanged<String?> onSelected;

  const ClassPickerRows({
    super.key,
    required this.options,
    required this.cycles,
    required this.selectedId,
    required this.canWrite,
    required this.onSelected,
  });

  @override
  State<ClassPickerRows> createState() => _ClassPickerRowsState();
}

class _ClassPickerRowsState extends State<ClassPickerRows> {
  /// Le cycle ouvert à la main quand il n'a pas de classe à choisir.
  String? _emptyCycle;

  @override
  void didUpdateWidget(covariant ClassPickerRows oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedId != null) _emptyCycle = null;
  }

  List<TimetableClassOption> _of(String? cycle, [String? level]) => [
    for (final o in widget.options)
      if (o.cycleCode == cycle && (level == null || o.levelCode == level)) o,
  ];

  void _openCycle(String cycle) {
    final classes = _of(cycle);
    if (classes.isEmpty) setState(() => _emptyCycle = cycle);
    widget.onSelected(classes.firstOrNull?.classroomId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selected = widget.options
        .where((o) => o.classroomId == widget.selectedId)
        .firstOrNull;
    final cycles = <String, String>{
      for (final c in widget.cycles) c.code: c.name,
      for (final o in widget.options) o.cycleCode: o.cycleName,
    };
    final cycle =
        _emptyCycle ??
        selected?.cycleCode ??
        widget.options.firstOrNull?.cycleCode;
    final inCycle = _of(cycle);
    final levels = <String, String>{
      for (final o in inCycle) o.levelCode: o.levelName,
    };
    final level = selected != null && selected.cycleCode == cycle
        ? selected.levelCode
        : levels.keys.firstOrNull;
    final classes = _of(cycle, level);
    final stacked =
        MediaQuery.textScalerOf(context).scale(1) >
        AppDimensions.agdTtTextScaleStacked;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (cycle != null)
          _Labelled(
            label: l10n.classTimetableCycle,
            stacked: stacked,
            child: AgendaSegmented<String>(
              value: cycle,
              semanticLabel: l10n.classTimetableCycle,
              segments: [
                for (final MapEntry(:key, :value) in cycles.entries)
                  AgendaSegment(key, value, count: _of(key).length),
              ],
              onChanged: _openCycle,
            ),
          ),
        AnimatedSwitcher(
          duration: etDuration(context, AppMotion.standard),
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topLeft,
            children: [...previous, ?current],
          ),
          child: Column(
            key: ValueKey('$cycle|$level'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (level != null)
                _Labelled(
                  label: l10n.classTimetableLevel,
                  stacked: stacked,
                  child: AgendaSegmented<String>(
                    value: level,
                    semanticLabel: l10n.classTimetableLevel,
                    segments: [
                      for (final MapEntry(:key, :value) in levels.entries)
                        AgendaSegment(
                          key,
                          value,
                          count: _of(cycle, key).length,
                        ),
                    ],
                    onChanged: (l) => widget.onSelected(
                      _of(cycle, l).firstOrNull?.classroomId,
                    ),
                  ),
                ),
              LayoutBuilder(
                builder: (context, constraints) => _Labelled(
                  label: l10n.classTimetableClass,
                  stacked:
                      stacked || !_fits(context, classes, constraints.maxWidth),
                  child: classes.isEmpty
                      ? Text(
                          l10n.agdTtNoClass,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textMuted,
                          ),
                        )
                      : Wrap(
                          spacing: AppSpacing.tight,
                          children: [
                            for (final o in classes)
                              ClassChip(
                                name: o.name,
                                status: o.statusFor(canWrite: widget.canWrite),
                                selected: o.classroomId == widget.selectedId,
                                onTap: () => widget.onSelected(o.classroomId),
                              ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Toutes les puces tiennent-elles à côté du libellé ? Au téléphone, non :
  /// il passe au-dessus et elles prennent toute la largeur.
  static bool _fits(
    BuildContext context,
    List<TimetableClassOption> classes,
    double width,
  ) {
    if (width >= AppDimensions.agdTtCopyWidth) return true;
    var total = AppDimensions.agdTtLabelWidth - AppSpacing.tight;
    for (final o in classes) {
      final painter = TextPainter(
        text: TextSpan(text: o.name, style: ClassChip.textStyle),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      total += painter.width + ClassChip.chrome + AppSpacing.tight;
      painter.dispose();
    }
    return total <= width;
  }
}

class _Labelled extends StatelessWidget {
  final String label;
  final bool stacked;
  final Widget child;

  const _Labelled({
    required this.label,
    required this.stacked,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final text = Text(
      label,
      style: AppTypography.labelMedium.copyWith(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w600,
      ),
    );
    if (stacked) {
      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [text, child],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppDimensions.minTouchTarget,
        ),
        child: Row(
          children: [
            SizedBox(width: AppDimensions.agdTtLabelWidth, child: text),
            Expanded(
              child: Align(alignment: Alignment.centerLeft, child: child),
            ),
          ],
        ),
      ),
    );
  }
}
