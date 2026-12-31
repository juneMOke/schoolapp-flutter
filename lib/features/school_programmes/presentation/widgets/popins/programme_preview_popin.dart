import 'package:dartz/dartz.dart' show Either;
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/popins/suivi_popin_parts.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/suivi_table.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/helpers/programme_labels.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/popins/async_popin_body.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'aperçu d'un programme : chaque classe, puis les chapitres par période.
class ProgrammePreviewPopin extends StatefulWidget {
  final ProgrammesOverview overview;
  final List<ProgrammeSummary> programmes;
  final int index;
  final Future<Either<Failure, ProgrammeDetail>> Function(String id) read;
  final ValueChanged<ProgrammeSummary> onOpen;
  final void Function(ProgrammeDetail programme, ProgrammeChapter chapter)
  onChapter;

  const ProgrammePreviewPopin({
    super.key,
    required this.overview,
    required this.programmes,
    required this.index,
    required this.read,
    required this.onOpen,
    required this.onChapter,
  });

  @override
  State<ProgrammePreviewPopin> createState() => _ProgrammePreviewPopinState();
}

class _ProgrammePreviewPopinState extends State<ProgrammePreviewPopin> {
  late int _index = widget.index;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final programme = widget.programmes[_index];
    final overview = widget.overview;
    return KubaPopin(
      width: AppDimensions.crsPopin,
      leading: ProgrammeTile(
        color: ProgrammeLabels.domain(overview.domainIndex(programme)),
        size: AppDimensions.crsTileHero,
      ),
      overtitle: overview.level?.name ?? '',
      title: programme.subject,
      head: [
        const SizedBox(height: AppSpacing.tight),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          children: [
            CoursHeroMeta(
              Icons.layers_outlined,
              l10n.opgChapters(programme.chapters),
            ),
            CoursHeroMeta(
              Icons.people_outline_rounded,
              l10n.opgClasses(overview.classes.length),
            ),
          ],
        ),
      ],
      body: AsyncPopinBody(
        key: ValueKey(programme.id),
        read: () => widget.read(programme.id),
        builder: _content,
      ),
      foot: PopinPager(
        index: _index,
        count: widget.programmes.length,
        onIndex: (i) => setState(() => _index = i),
        previousTooltip: l10n.opgPreviousProgramme,
        nextTooltip: l10n.opgNextProgramme,
        label: l10n.opgOpenProgramme,
        icon: Icons.menu_book_outlined,
        onOpen: () {
          Navigator.of(context).pop();
          widget.onOpen(programme);
        },
      ),
    );
  }

  Widget _content(BuildContext context, ProgrammeDetail programme) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        for (final (i, c) in programme.classes.indexed)
          KubaPopinCard(child: _class(context, l10n, programme, c, i)),
        if (programme.chapters.isEmpty)
          ProgrammeEmptyLine(
            l10n.opgNoChapterHint(
              ProgrammeLabels.classes(l10n, programme.classes),
            ),
          ),
        for (final (period, chapters) in programme.byPeriod)
          if (chapters.isNotEmpty)
            KubaPopinCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.md,
                children: [
                  PopinCardTitle(
                    icon: Icons.calendar_today_outlined,
                    title: ProgrammeLabels.period(l10n, period),
                    detail: l10n.opgLessons(
                      chapters.fold(0, (sum, c) => sum + c.lessons.length),
                    ),
                  ),
                  for (final chapter in chapters)
                    Row(
                      spacing: AppSpacing.sm,
                      children: [
                        Expanded(
                          child: SuiviLead(
                            tile: ChapterNumber(programme.numberOf(chapter)),
                            title: chapter.title,
                            subtitle: ProgrammeLabels.lessons(l10n, chapter),
                          ),
                        ),
                        EteeloRowEyeButton(
                          tooltip: l10n.opgPreview(chapter.title),
                          onPressed: () => widget.onChapter(programme, chapter),
                        ),
                      ],
                    ),
                ],
              ),
            ),
      ],
    );
  }

  Widget _class(
    BuildContext context,
    AppLocalizations l10n,
    ProgrammeDetail programme,
    ProgrammeClass c,
    int index,
  ) {
    final progress = programme.summary.of(c.id);
    final chapter = programme.chapter(progress?.currentChapterId);
    final idle = progress == null || progress.idle || progress.seen == null;
    final late = progress?.late ?? false;
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textMutedAa,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.md,
      children: [
        CoursClassTile(className: c.name, toneIndex: index),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Text(
                idle
                    ? l10n.opgIdleLong
                    : chapter == null
                    ? l10n.opgFinished
                    : '${programme.numberOf(chapter)}. ${chapter.title}',
                style: AppTypography.titleSmall,
              ),
              if (progress != null && progress.teachers.isNotEmpty)
                Text(
                  ProgrammeLabels.join(l10n, [
                    for (final t in progress.teachers) t.name,
                  ]),
                  style: muted,
                ),
              if (!idle) ...[
                const SizedBox(height: AppSpacing.xs / 2),
                ResultsGauge(
                  percent: progress.seen!.toDouble(),
                  marker: progress.expected?.toDouble(),
                  markerColor: AppColors.bleuProfond,
                  color: late ? AppColors.error : AppColors.vertSavane,
                  height: AppDimensions.crsGauge,
                  roundEnd: true,
                ),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '${progress.seen} %',
                      style: AppTypography.labelLarge.copyWith(
                        fontWeight: FontWeight.w700,
                        color: late ? AppColors.error : AppColors.textPrimary,
                      ),
                    ),
                    if (progress.expected case final expected?) ...[
                      Text(l10n.opgExpected(expected), style: muted),
                      late
                          ? EteeloTonePill(
                              icon: Icons.history_rounded,
                              label: l10n.opgLate,
                              ink: AppColors.error,
                              soft: AppColors.crsLowSoft,
                            )
                          : EteeloTonePill(
                              icon: Icons.check_rounded,
                              label: l10n.opgOnTime,
                              ink: AppColors.vertSavane,
                              soft: AppColors.crsDoneSoft,
                            ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
