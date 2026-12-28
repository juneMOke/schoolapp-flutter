import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_load.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/lists/student_search.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_banner.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_env.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_look.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/home/student_finder.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/home/waiting_strip.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'accueil : les nombres de l'école, la recherche, les élèves en attente,
/// puis les classes ([panel]).
class ListsHome extends StatelessWidget {
  final ClassesBoard board;
  final ListsEnv env;
  final ValueChanged<StudentHit> onStudent;
  final VoidCallback onDistribution;
  final Widget panel;

  const ListsHome({
    super.key,
    required this.board,
    required this.env,
    required this.onStudent,
    required this.onDistribution,
    required this.panel,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final waiting = board.levels.fold(0, (sum, l) => sum + l.unplaced.length);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        _banner(context, l10n, waiting),
        StudentFinder(board: board, env: env, onOpen: onStudent),
        if (waiting > 0) WaitingStrip(count: waiting, onOpen: onDistribution),
        panel,
      ],
    );
  }

  Widget _banner(BuildContext context, AppLocalizations l10n, int waiting) {
    final load = board.levels.fold(
      const ClassLoad(),
      (sum, l) => sum + l.placedLoad,
    );
    final classes = board.classes.length;
    final cycles = board.cycles.where(
      (c) => c.levels.any((l) => l.classes.isNotEmpty),
    );
    String share(int part) =>
        l10n.clsListPercent(ListsText.percent(part, load.total));
    return ListsBanner(
      overtitle: l10n.clsListEyebrow,
      title: l10n.clsListTitle,
      intro: Text(l10n.clsListIntro),
      summary: l10n.clsListSummary(env.yearName, classes, cycles.length),
      tiles: [
        ListsTile(
          icon: Icons.group_outlined,
          label: l10n.clsListTileStudents,
          value: load.total,
          hint: l10n.clsListTileStudentsHint,
          lead: true,
        ),
        // Au téléphone, le résumé au-dessus dit déjà le nombre de classes.
        if (!ListsEnv.isNarrow(context))
          ListsTile(
            icon: Icons.grid_view_outlined,
            label: l10n.clsListTileClasses,
            value: classes,
            hint: l10n.clsListTileClassesHint(cycles.length),
          ),
        ListsTile(
          icon: Icons.female,
          label: l10n.clsListTileGirls,
          value: load.girls,
          hint: share(load.girls),
          figure: AppColors.clsListGirlsOnBanner,
        ),
        ListsTile(
          icon: Icons.male,
          label: l10n.clsListTileBoys,
          value: load.boys,
          hint: share(load.boys),
          figure: AppColors.clsListBoysOnBanner,
        ),
        if (!env.ownClassesOnly)
          ListsTile(
            icon: Icons.person_add_alt,
            label: l10n.clsListTileWaiting,
            value: waiting,
            hint: l10n.clsListTileWaitingHint,
            figure: AppColors.orDoux,
            onTap: onDistribution,
          ),
      ],
    );
  }
}
