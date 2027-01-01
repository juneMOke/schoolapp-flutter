import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_tabs.dart';
import 'package:school_app_flutter/core/components/results/banner/results_banner_controls.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero_figures.dart';
import 'package:school_app_flutter/features/class_courses/presentation/cubit/class_courses_cubit.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau : la classe, le choix du niveau puis de la classe, les tuiles.
class ClassCoursesHero extends StatelessWidget {
  final ClassCoursesState state;
  final ClassCoursesCubit cubit;

  const ClassCoursesHero({super.key, required this.state, required this.cubit});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final data = state.data;
    final name = state.classroom?.name;
    final classes = state.classes ?? const <TimetableClassOption>[];
    return CoursHero(
      eyebrow: l10n.occEyebrow,
      title: name ?? l10n.subMenuClassCourses,
      leading: name == null
          ? null
          : ProgrammeTile(
              color: AppColors.bleuArdoise,
              text: name,
              size: AppDimensions.crsTileHero,
            ),
      meta: [
        if (data != null) ...[
          CoursHeroMeta(
            Icons.menu_book_outlined,
            l10n.occCourses(data.active.length),
          ),
          CoursHeroMeta(Icons.schedule_rounded, l10n.occHours(data.hours)),
          CoursHeroMeta(
            Icons.people_outline_rounded,
            l10n.occStudents(data.students),
          ),
          if (data.room case final room?)
            CoursHeroMeta(Icons.meeting_room_outlined, l10n.occRoom(room)),
        ],
      ],
      blocks: [
        if (classes.length > 1) _choices(context, l10n, classes),
        if (data != null && data.active.isNotEmpty) _figures(context, l10n),
      ],
    );
  }

  Widget _choices(
    BuildContext context,
    AppLocalizations l10n,
    List<TimetableClassOption> classes,
  ) {
    final levels = <String, TimetableClassOption>{};
    for (final c in classes) {
      levels.putIfAbsent(ClassCoursesState.levelKey(c)!, () => c);
    }
    String label(TimetableClassOption level) =>
        levels.values.where((l) => l.levelName == level.levelName).length > 1
        ? '${level.levelName} · ${level.cycleName}'
        : level.levelName;
    final siblings = state.siblings;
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
            selected: ClassCoursesState.levelKey(state.classroom),
            // Changer de niveau ouvre sa première classe.
            onSelected: (key) => cubit.selectClass(levels[key]!.classroomId),
          ),
        if (siblings.length > 1)
          _Choice(
            semanticsLabel: l10n.occClasses,
            options: [
              for (final c in siblings) (value: c.classroomId, label: c.name),
            ],
            selected: state.classroomId,
            onSelected: cubit.selectClass,
          ),
      ],
    );
  }

  Widget _figures(BuildContext context, AppLocalizations l10n) =>
      CoursHeroFigures<CoursesView>(
        semanticsLabel: l10n.occViews,
        selected: state.view,
        onSelected: cubit.show,
        pairs: true,
        figures: [
          (
            value: CoursesView.all,
            icon: Icons.menu_book_outlined,
            label: l10n.occAll,
            count: state.data!.active.length,
            detail: null,
          ),
          (
            value: CoursesView.toPlace,
            icon: Icons.calendar_today_outlined,
            label: l10n.occToPlace,
            count: state.data!.active.where((c) => c.toPlace).length,
            detail: l10n.occToPlaceDetail,
          ),
          (
            value: CoursesView.toAssign,
            icon: Icons.person_outline_rounded,
            label: l10n.occToAssign,
            count: state.data!.active.where((c) => c.toAssign).length,
            detail: l10n.occToAssignDetail,
          ),
        ],
      );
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
