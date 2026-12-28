import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_action.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_roster.dart';
import 'package:school_app_flutter/features/classes/domain/lists/student_age.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_banner.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_env.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau d'une classe : titulaire, salle, rang, et les tuiles Filles et
/// Garçons qui filtrent le tableau.
class RoomBanner extends StatelessWidget {
  final BoardCycle cycle;
  final BoardLevel level;
  final BoardClass classroom;
  final ClassSequence sequence;
  final ListsEnv env;
  final RosterGender filter;
  final ValueChanged<RosterGender> onFilter;
  final VoidCallback onBack;
  final void Function(BoardClass classroom, {required bool forward}) onGo;
  final VoidCallback onTeacher;

  const RoomBanner({
    super.key,
    required this.cycle,
    required this.level,
    required this.classroom,
    required this.sequence,
    required this.env,
    required this.filter,
    required this.onFilter,
    required this.onBack,
    required this.onGo,
    required this.onTeacher,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final load = classroom.load;
    final suspended = classroom.suspended.length;
    final rank = sequence.rankOf(classroom.id);
    final previous = sequence.previousOf(classroom.id);
    final next = sequence.nextOf(classroom.id);
    final age = env.personal
        ? StudentAge.mean(classroom.active.map((s) => s.birthDate), env.today)
        : null;
    String share(int part) =>
        l10n.clsListPercent(ListsText.percent(part, load.total));
    void toggle(RosterGender gender) =>
        onFilter(filter == gender ? RosterGender.all : gender);
    return ListsBanner(
      overtitle: '${ListsText.cycle(l10n, cycle)} · ${level.name}',
      title: classroom.name,
      intro: _RoomIntro(classroom: classroom, env: env, onTeacher: onTeacher),
      summary: rank == null
          ? l10n.clsListRankEmpty
          : l10n.clsListRank(rank, sequence.length),
      actions: [
        KubaBannerAction(
          label: l10n.clsListBack,
          icon: Icons.arrow_back,
          onPressed: onBack,
          fill: AppColors.surfaceRaised,
          ink: AppColors.financeInk,
          corners: AppRadius.brMd,
        ),
        _Step(
          icon: Icons.arrow_back,
          label: l10n.clsListPrevious,
          target: previous,
          onGo: (c) => onGo(c, forward: false),
        ),
        _Step(
          icon: Icons.arrow_forward,
          label: l10n.clsListNext,
          target: next,
          onGo: (c) => onGo(c, forward: true),
        ),
      ],
      tiles: [
        ListsTile(
          icon: Icons.group_outlined,
          label: l10n.clsListTileStudents,
          value: load.total,
          hint: suspended == 0
              ? l10n.clsListActiveInClass
              : l10n.clsListSuspendedAside(suspended),
          lead: true,
        ),
        ListsTile(
          icon: Icons.female,
          label: l10n.clsListTileGirls,
          value: load.girls,
          hint: share(load.girls),
          figure: AppColors.clsListGirlsOnBanner,
          selected: filter == RosterGender.girls,
          onTap: () => toggle(RosterGender.girls),
        ),
        ListsTile(
          icon: Icons.male,
          label: l10n.clsListTileBoys,
          value: load.boys,
          hint: share(load.boys),
          figure: AppColors.clsListBoysOnBanner,
          selected: filter == RosterGender.boys,
          onTap: () => toggle(RosterGender.boys),
        ),
        if (age != null && !ListsEnv.isNarrow(context))
          ListsTile(
            icon: Icons.calendar_today_outlined,
            label: l10n.clsListMeanAge,
            value: age,
            format: (value) =>
                l10n.clsListMeanAgeValue(ListsText.decimal(l10n, value)),
            hint: l10n.clsListAsOf(ListsText.longDay(l10n, env.today)),
          ),
      ],
    );
  }
}

/// « Titulaire : M. … · Salle 105 », et le choix du titulaire. Sans droit, le
/// bouton reste : il dit pourquoi.
class _RoomIntro extends StatelessWidget {
  final BoardClass classroom;
  final ListsEnv env;
  final VoidCallback onTeacher;

  const _RoomIntro({
    required this.classroom,
    required this.env,
    required this.onTeacher,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final teacher = classroom.teacher;
    final room = classroom.room?.trim() ?? '';
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      children: [
        Text(
          [
            teacher == null
                ? l10n.clsListNoTeacher
                : l10n.clsListTeacher(ListsText.teacher(l10n, teacher)),
            if (room.isNotEmpty) l10n.clsListRoom(room),
          ].join(' · '),
        ),
        // L'enseignant consulte : le titulaire n'est pas son affaire.
        if (!env.ownClassesOnly)
          TextButton.icon(
            onPressed: onTeacher,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.orDoux,
              minimumSize: const Size.square(AppDimensions.minTouchTarget),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            ),
            icon: const Icon(
              Icons.edit_outlined,
              size: AppDimensions.detailMiniIconSize,
            ),
            label: Text(
              teacher == null
                  ? l10n.clsListHomeroomSet
                  : l10n.clsListHomeroomEdit,
            ),
          ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  final IconData icon;
  final String label;
  final BoardClass? target;
  final ValueChanged<BoardClass> onGo;

  const _Step({
    required this.icon,
    required this.label,
    required this.target,
    required this.onGo,
  });

  @override
  Widget build(BuildContext context) {
    final target = this.target;
    return IconButton(
      tooltip: target == null ? label : '$label : ${target.name}',
      onPressed: target == null ? null : () => onGo(target),
      icon: Icon(icon, size: AppDimensions.hrInsightIconSize),
      style: IconButton.styleFrom(
        foregroundColor: AppColors.kubaBannerOn,
        disabledForegroundColor: AppColors.kubaBannerOnFaint,
        backgroundColor: AppColors.kubaBannerTile,
        minimumSize: const Size.square(AppDimensions.minTouchTarget),
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.brMd,
          side: BorderSide(color: AppColors.calendarBannerTileBorder),
        ),
      ),
    );
  }
}
