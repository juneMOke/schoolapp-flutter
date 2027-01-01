import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_tabs.dart';
import 'package:school_app_flutter/core/components/results/banner/results_banner_controls.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le choix du niveau, puis de la classe, dans un bandeau sombre.
class ClassroomChoice extends StatelessWidget {
  final List<TimetableClassOption> classes;
  final TimetableClassOption? selected;
  final ValueChanged<String> onSelected;

  const ClassroomChoice({
    super.key,
    required this.classes,
    required this.selected,
    required this.onSelected,
  });

  /// Un même code de niveau peut servir dans deux cycles.
  static String? _levelKey(TimetableClassOption? c) =>
      c == null ? null : '${c.cycleCode}|${c.levelCode}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final levels = <String, TimetableClassOption>{};
    for (final c in classes) {
      levels.putIfAbsent(_levelKey(c)!, () => c);
    }
    String label(TimetableClassOption level) =>
        levels.values.where((l) => l.levelName == level.levelName).length > 1
        ? '${level.levelName} · ${level.cycleName}'
        : level.levelName;
    final siblings = [
      for (final c in classes)
        if (_levelKey(c) == _levelKey(selected)) c,
    ];
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (levels.length > 1)
          _Choice(
            semanticsLabel: l10n.occLevels,
            options: [
              for (final MapEntry(:key, :value) in levels.entries)
                (value: key, label: label(value)),
            ],
            selected: _levelKey(selected),
            // Changer de niveau ouvre sa première classe.
            onSelected: (key) => onSelected(levels[key]!.classroomId),
          ),
        if (siblings.length > 1)
          _Choice(
            semanticsLabel: l10n.occClasses,
            options: [
              for (final c in siblings) (value: c.classroomId, label: c.name),
            ],
            selected: selected?.classroomId,
            onSelected: onSelected,
          ),
      ],
    );
  }
}

/// Des onglets, ou une liste au-delà de trois choix.
class _Choice extends StatelessWidget {
  static const _maxTabs = 3;

  final String semanticsLabel;
  final List<({String value, String label})> options;
  final String? selected;
  final ValueChanged<String> onSelected;

  const _Choice({
    required this.semanticsLabel,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final narrow = AgendaHero.isNarrow(context);
      final selected = this.selected;
      if (options.length <= _maxTabs && selected != null) {
        return KubaBannerTabs<String>(
          expand: narrow,
          semanticsLabel: semanticsLabel,
          selected: selected,
          onSelected: onSelected,
          tabs: [
            for (final o in options)
              KubaBannerTab(value: o.value, label: o.label),
          ],
        );
      }
      return SizedBox(
        width: narrow ? box.maxWidth : AppDimensions.opgClassCard,
        child: ResultsBannerSelect<String>(
          semanticsLabel: semanticsLabel,
          placeholder: semanticsLabel,
          options: options,
          value: selected,
          onChanged: onSelected,
        ),
      );
    },
  );
}
