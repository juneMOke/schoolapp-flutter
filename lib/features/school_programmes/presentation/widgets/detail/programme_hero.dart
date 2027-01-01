import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero_outline_button.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/helpers/programme_labels.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/detail/programme_class_cards.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau d'un programme : ses deux gestes, et où en est chaque classe.
class ProgrammeHero extends StatelessWidget {
  final ProgrammeDetail programme;
  final bool ordering;
  final VoidCallback onBack;

  /// Nuls : hors connexion, ou rien à déplacer.
  final VoidCallback? onAdd;
  final VoidCallback? onOrder;
  final VoidCallback onHistory;
  final ValueChanged<ProgrammeChapter> onChapter;

  const ProgrammeHero({
    super.key,
    required this.programme,
    required this.ordering,
    required this.onBack,
    required this.onAdd,
    required this.onOrder,
    required this.onHistory,
    required this.onChapter,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = programme;
    final narrow = AgendaHero.isNarrow(context);
    final acts = !ordering && p.chapters.isNotEmpty;
    return CoursHero(
      back: (l10n.opgTitle, onBack),
      leading: ProgrammeTile(
        color: AppColors.terreCuite,
        size: AppDimensions.crsTileHero,
        text: p.levelName.split(' ').first,
      ),
      eyebrow: l10n.opgClassesOf(
        p.levelName,
        p.classes.length,
        ProgrammeLabels.classes(l10n, p.classes),
      ),
      title: p.summary.subject,
      meta: [
        CoursHeroMeta(
          Icons.layers_outlined,
          l10n.opgChapters(p.chapters.length),
        ),
        if (p.chapters.isNotEmpty)
          CoursHeroMeta(
            Icons.checklist_rounded,
            l10n.opgLessons(p.summary.lessons),
          ),
        if (p.lastChange case final change?)
          TextButton.icon(
            onPressed: onHistory,
            icon: const Icon(
              Icons.history_rounded,
              size: AppDimensions.crsMetaIcon,
            ),
            label: Text(
              l10n.opgOrderChanged(ProgrammeLabels.day(context, change.at)),
            ),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.kubaBannerOn,
              textStyle: AppTypography.resultsBannerText.copyWith(
                decoration: TextDecoration.underline,
              ),
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, AppDimensions.minTouchTarget),
            ),
          ),
      ],
      action: !acts || narrow ? null : _actions(l10n, box: null),
      blocks: [
        // Sous 760, à côté du titre, ils l'écraseraient.
        if (acts && narrow)
          LayoutBuilder(builder: (context, box) => _actions(l10n, box: box)),
        if (!ordering && p.chapters.isNotEmpty && p.classes.isNotEmpty)
          ProgrammeClassCards(programme: programme, onChapter: onChapter),
      ],
    );
  }

  /// L'un sous l'autre au téléphone, côte à côte ailleurs.
  Widget _actions(AppLocalizations l10n, {required BoxConstraints? box}) {
    final buttons = [
      CoursHeroOutlineButton(
        label: l10n.opgAddChapter,
        icon: Icons.add_rounded,
        onPressed: onAdd,
      ),
      // Tout est commencé : le geste n'existe plus, le panneau dit pourquoi.
      if (programme.canReorder)
        KubaButton(
          label: l10n.opgChangeOrder,
          icon: Icons.layers_outlined,
          onPressed: onOrder,
        ),
    ];
    return box != null && box.maxWidth < AppBreakpoints.classCourseRowMin
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: buttons,
          )
        : Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: buttons,
          );
  }
}
