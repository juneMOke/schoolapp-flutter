import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/app_confirmation_dialog.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/popins/suivi_popin_parts.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/helpers/programme_labels.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/popins/chapter_lesson_row.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/popins/programme_gesture.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un chapitre : où en est chaque classe, et chacune de ses leçons.
class ChapterPopin extends StatefulWidget {
  final ProgrammeDetail programme;
  final int index;

  /// Ouvre le formulaire, cette fenêtre refermée ; nul, hors connexion.
  final ValueChanged<ProgrammeChapter>? onEdit;

  /// Nul, hors connexion.
  final Future<GestureResult> Function(ProgrammeChapter chapter)? adopt;

  const ChapterPopin({
    super.key,
    required this.programme,
    required this.index,
    required this.onEdit,
    required this.adopt,
  });

  @override
  State<ChapterPopin> createState() => _ChapterPopinState();
}

class _ChapterPopinState extends State<ChapterPopin> {
  late int _index = widget.index;
  bool _busy = false;
  GestureResult? _result;

  ProgrammeDetail get _programme => widget.programme;
  ProgrammeChapter get _chapter => _programme.chapters[_index];

  Future<void> _adopt() async {
    final l10n = AppLocalizations.of(context)!;
    final chapter = _chapter;
    final sure = await showAppConfirmationDialog(
      context: context,
      title: l10n.opgAdopt,
      message: l10n.opgAdoptHint(chapter.author?.name ?? ''),
      confirmLabel: l10n.opgAdopt,
      cancelLabel: l10n.cancel,
    );
    if (!sure || !mounted) return;
    setState(() => _busy = true);
    final result = await widget.adopt!(chapter);
    if (!mounted) return;
    if (result is GestureOutdated) {
      Navigator.of(context).pop(result);
      return;
    }
    setState(() {
      _busy = false;
      _result = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final chapter = _chapter;
    final result = _result;
    final ofTeacher = !chapter.ofSchool;
    return KubaPopin(
      width: AppDimensions.crsPopin,
      leading: ProgrammeTile(
        color: AppColors.terreCuite,
        size: AppDimensions.crsTileHero,
        text: '${_index + 1}',
      ),
      overtitle: '${_programme.summary.subject}, ${_programme.levelName}',
      title: chapter.title,
      locked: _busy || result is GestureDone,
      overlay: result is GestureDone
          ? EtConfirmOverlay(
              label: l10n.opgAdopted,
              onDone: () => Navigator.of(context).pop(result),
            )
          : null,
      head: [
        const SizedBox(height: AppSpacing.tight),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          children: [
            CoursHeroMeta(
              Icons.calendar_today_outlined,
              ProgrammeLabels.period(l10n, _programme.period(chapter.periodId)),
            ),
            CoursHeroMeta(
              Icons.checklist_rounded,
              ProgrammeLabels.lessons(l10n, chapter),
            ),
            if (ofTeacher && chapter.author != null)
              CoursHeroMeta(
                Icons.person_outline_rounded,
                l10n.opgAddedBy(chapter.author!.name),
              ),
          ],
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (result is GestureFailed)
            EteeloNotice.error(ProgrammeLabels.failure(l10n, result.failure)),
          KubaPopinCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, c) in _programme.classes.indexed) ...[
                  if (i > 0) const Divider(height: AppSpacing.xl),
                  _class(l10n, chapter, c, i),
                ],
              ],
            ),
          ),
          KubaPopinCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                PopinCardTitle(
                  icon: Icons.checklist_rounded,
                  title: l10n.opgLessons(chapter.lessons.length),
                ),
                for (final (i, lesson) in chapter.lessons.indexed) ...[
                  if (i > 0) const Divider(height: 1),
                  ChapterLessonRow(
                    programme: _programme,
                    chapter: chapter,
                    lesson: lesson,
                    number: i + 1,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      foot: _foot(l10n, chapter, ofTeacher),
    );
  }

  Widget _foot(
    AppLocalizations l10n,
    ProgrammeChapter chapter,
    bool ofTeacher,
  ) {
    final (label, icon, onPressed) = ofTeacher
        ? (
            l10n.opgAdopt,
            Icons.school_outlined,
            widget.adopt == null || _busy ? null : _adopt,
          )
        : (
            l10n.opgEdit,
            Icons.edit_outlined,
            widget.onEdit == null
                ? null
                : () {
                    Navigator.of(context).pop();
                    widget.onEdit!(chapter);
                  },
          );
    return PopinPager(
      index: _index,
      count: _programme.chapters.length,
      onIndex: (i) => setState(() {
        _index = i;
        _result = null;
      }),
      previousTooltip: l10n.opgPreviousChapter,
      nextTooltip: l10n.opgNextChapter,
      label: label,
      icon: icon,
      onOpen: onPressed,
      busy: _busy,
      secondary: KubaButton(
        label: l10n.opgClose,
        tone: KubaButtonTone.outline,
        onPressed: _busy ? null : () => Navigator.of(context).pop(),
      ),
    );
  }

  Widget _class(
    AppLocalizations l10n,
    ProgrammeChapter chapter,
    ProgrammeClass c,
    int index,
  ) => Row(
    spacing: AppSpacing.md,
    children: [
      CoursClassTile(className: c.name, toneIndex: index),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.xs,
          children: [
            ChapterStateCell(chapter: chapter, classroomId: c.id),
            if (_programme.summary.of(c.id)?.teachers case final teachers?
                when teachers.isNotEmpty)
              Text(
                ProgrammeLabels.join(l10n, [for (final t in teachers) t.name]),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMutedAa,
                ),
              ),
          ],
        ),
      ),
    ],
  );
}
