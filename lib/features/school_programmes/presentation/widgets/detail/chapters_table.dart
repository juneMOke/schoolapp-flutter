import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_flash_halo.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/academics_class_visual.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/suivi_table.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/cubit/school_programmes_cubit.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/helpers/programme_labels.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les chapitres d'un programme par période, et leur état dans chaque classe.
class ChaptersTable extends StatelessWidget {
  final ProgrammeDetail programme;
  final ProgrammesFlash? flash;
  final ValueChanged<ProgrammeChapter> onOpen;

  /// La sous-branche montrée ; nulle, toutes. Un chapitre garde son numéro.
  final String? branchId;

  /// Les pastilles d'un chapitre ; nul, l'enseignant qui l'a ajouté.
  final Widget? Function(ProgrammeChapter chapter)? pillsOf;

  const ChaptersTable({
    super.key,
    required this.programme,
    required this.flash,
    required this.onOpen,
    this.branchId,
    this.pillsOf,
  });

  static const _padding = EdgeInsets.symmetric(
    horizontal: AppSpacing.lg,
    vertical: AppSpacing.md,
  );

  /// Une bande par période, puis ses chapitres ; sans chapitre, une phrase.
  List<(ProgrammePeriod?, ProgrammeChapter?, bool)> get _lines => [
    for (final (period, all) in programme.byPeriod)
      if ([
            for (final c in all)
              if (branchId == null || c.branchId == branchId) c,
          ]
          case final chapters when branchId == null || chapters.isNotEmpty) ...[
        (period, null, true),
        if (chapters.isEmpty) (period, null, false),
        for (final chapter in chapters) (period, chapter, false),
      ],
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final l10n = AppLocalizations.of(context)!;
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final classes = programme.classes;
      final lines = _lines;
      final compact =
          box.maxWidth <
          AppDimensions.opgLeadMin +
              classes.length * AppDimensions.opgColClass +
              AppDimensions.opgColEye;
      final classWidth =
          scale *
          (compact
              ? AppDimensions.opgColClassCompact
              : AppDimensions.opgColClass);
      final minWidth =
          AppDimensions.opgLeadMin * scale +
          classes.length * classWidth +
          AppDimensions.opgColEye;
      if (box.maxWidth < minWidth) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            for (final (i, (period, chapter, band)) in lines.indexed)
              if (band)
                _band(l10n, period, rounded: true)
              else if (chapter == null)
                _none(l10n)
              else
                _rise(i, _card(context, chapter)),
          ],
        );
      }
      final widths = <double?>[
        null,
        for (final _ in classes) classWidth,
        AppDimensions.opgColEye,
      ];
      return EteeloColumnTable(
        minWidth: minWidth,
        tone: kCoursTableTone,
        headerPadding: _padding,
        widths: widths,
        headers: [
          l10n.opgColChapter,
          for (final c in classes)
            compact ? ClassroomIdentity.inText(c.name) : c.name,
          '',
        ],
        rowCount: lines.length,
        row: (context, i) {
          final (period, chapter, band) = lines[i];
          if (band) return _band(l10n, period);
          if (chapter == null) return _none(l10n);
          return _flashed(
            chapter,
            EteeloColumnTableRow(
              widths: widths,
              padding: _padding,
              hoverBackground: AppColors.crsStat,
              focusOutline: AppColors.orDoux,
              onTap: () => onOpen(chapter),
              cells: [
                _lead(l10n, chapter),
                for (final c in classes)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: AppSpacing.md,
                    ),
                    child: ChapterStateCell(
                      chapter: chapter,
                      classroomId: c.id,
                    ),
                  ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: _eye(l10n, chapter),
                ),
              ],
            ),
          );
        },
      );
    },
  );

  static Widget _rise(int i, Widget child) => EtRiseIn(
    delay: AppMotion.stagger * i.clamp(0, 8),
    offset: const Offset(0, AppSpacing.md),
    child: child,
  );

  Widget _flashed(ProgrammeChapter chapter, Widget child) => EtFlash(
    key: ValueKey(chapter.id),
    flashId: (flash?.keys.contains(chapter.id) ?? false) ? flash!.id : null,
    tone: EtTone.ok,
    playOnMount: true,
    child: child,
  );

  Widget _band(
    AppLocalizations l10n,
    ProgrammePeriod? period, {
    bool rounded = false,
  }) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppSpacing.sm,
    ),
    decoration: BoxDecoration(
      color: AppColors.opgBand,
      borderRadius: rounded ? AppRadius.brSm : null,
      border: rounded
          ? null
          : const Border(bottom: BorderSide(color: AppColors.border)),
    ),
    child: Row(
      spacing: AppSpacing.sm,
      children: [
        const Icon(
          Icons.calendar_today_outlined,
          size: AppDimensions.crsMetaIcon,
          color: AppColors.warningInk,
        ),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              ProgrammeLabels.period(l10n, period),
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.warningInk,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _none(AppLocalizations l10n) => Padding(
    padding: _padding,
    child: Text(
      l10n.opgNoChapterInPeriod,
      style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
    ),
  );

  Widget _lead(AppLocalizations l10n, ProgrammeChapter chapter) => SuiviLead(
    tile: ChapterNumber(programme.numberOf(chapter)),
    title: chapter.title,
    subtitle: ProgrammeLabels.lessons(l10n, chapter),
    pills: pillsOf != null
        ? pillsOf!(chapter)
        : chapter.ofSchool || chapter.author == null
        ? null
        : EteeloTonePill(
            icon: Icons.person_outline_rounded,
            label: l10n.opgAddedBy(chapter.author!.name),
            ink: AppColors.bleuArdoise,
            soft: AppColors.bleuArdoiseSoft,
            maxLines: 2,
          ),
  );

  Widget _eye(AppLocalizations l10n, ProgrammeChapter chapter) =>
      EteeloRowEyeButton(
        tooltip: l10n.opgPreview(chapter.title),
        onPressed: () => onOpen(chapter),
      );

  Widget _card(BuildContext context, ProgrammeChapter chapter) {
    final l10n = AppLocalizations.of(context)!;
    return _flashed(
      chapter,
      Material(
        color: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.brLg,
          side: BorderSide(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onOpen(chapter),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                Row(
                  spacing: AppSpacing.sm,
                  children: [
                    Expanded(child: _lead(l10n, chapter)),
                    _eye(l10n, chapter),
                  ],
                ),
                for (final c in programme.classes)
                  Row(
                    spacing: AppSpacing.md,
                    children: [
                      SizedBox(
                        width: MediaQuery.textScalerOf(
                          context,
                        ).scale(AppSpacing.xxxl),
                        child: Text(
                          ClassroomIdentity.inText(c.name),
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.textMutedAa,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: ChapterStateCell(
                            chapter: chapter,
                            classroomId: c.id,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
