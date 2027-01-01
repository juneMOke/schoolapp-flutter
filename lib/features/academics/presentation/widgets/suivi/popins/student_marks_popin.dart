import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/person_name_comparator.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/moyenne_eleve.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/academics_notation_visuals.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation_marks_view.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Notes par élève » : la moyenne de chacun sur la période, au classement ou
/// par ordre alphabétique.
///
/// La moyenne est celle du serveur (chaque note rapportée à son barème, puis
/// pondérée). Un total de points dirait autre chose dès que deux barèmes
/// diffèrent : la ligne montre donc les notes comptées, pas des points.
class StudentMarksPopin extends StatefulWidget {
  final CourseTracking course;
  final CoursePeriod period;
  final DateTime today;

  const StudentMarksPopin({
    super.key,
    required this.course,
    required this.period,
    required this.today,
  });

  /// Le rang de chacun, ex æquo compris (1, 2, 2, 4) ; égalité au pourcentage
  /// affiché. Un élève sans moyenne n'est pas classé.
  static List<({int? rank, MoyenneEleve student})> ranked(
    List<MoyenneEleve> students,
  ) {
    final alpha = [...students]..sort(_byName);
    final graded = [
      for (final s in alpha)
        if (s.moyenne != null) s,
    ];
    int above(MoyenneEleve s) =>
        graded.where((o) => o.moyenne!.round() > s.moyenne!.round()).length;
    final rows = [for (final s in graded) (rank: above(s) + 1, student: s)]
      ..sort((a, b) {
        final byRank = a.rank.compareTo(b.rank);
        return byRank != 0 ? byRank : _byName(a.student, b.student);
      });
    return [
      for (final r in rows) (rank: r.rank, student: r.student),
      for (final s in alpha)
        if (s.moyenne == null) (rank: null, student: s),
    ];
  }

  static final Comparator<MoyenneEleve> _byName = PersonNameComparator.by(
    lastName: (s) => s.lastName,
    surname: (s) => s.middleName,
    firstName: (s) => s.firstName,
    id: (s) => s.studentId,
  );

  @override
  State<StudentMarksPopin> createState() => _StudentMarksPopinState();
}

class _StudentMarksPopinState extends State<StudentMarksPopin> {
  bool _alphabetical = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final period = widget.period;
    final average = period.average;
    final missing =
        period.enteredOn(widget.today) < period.expectedOn(widget.today);
    var rows = StudentMarksPopin.ranked(period.students);
    if (_alphabetical) {
      rows = [...rows]
        ..sort((a, b) => StudentMarksPopin._byName(a.student, b.student));
    }
    return KubaPopin(
      width: AppDimensions.crsPopin,
      leading: CoursClassTile(
        className: widget.course.className,
        toneIndex: widget.course.toneIndex,
        size: AppDimensions.crsTileHero,
      ),
      overtitle: l10n.crsEvCourseDate(
        widget.course.branche,
        widget.course.className,
      ),
      title: l10n.crsEvStudentMarks,
      head: [
        const SizedBox(height: AppSpacing.tight),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          children: [
            CoursHeroMeta(
              Icons.calendar_today_outlined,
              SuiviLabels.period(l10n, period),
            ),
            CoursHeroMeta(
              Icons.assignment_outlined,
              l10n.crsEvEvaluations(period.evaluations.length),
            ),
            if (average != null)
              CoursHeroMeta(
                Icons.trending_up_rounded,
                l10n.crsEvAverageMeta(formatPercent(average)),
              ),
          ],
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (missing) EteeloNotice.warning(l10n.crsEvProvisionalWarning),
          Semantics(
            container: true,
            explicitChildNodes: true,
            label: l10n.crsEvSortSemantics,
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final (label, alphabetical) in [
                  (l10n.crsEvRanking, false),
                  (l10n.crsEvAlphabetical, true),
                ])
                  Semantics(
                    selected: _alphabetical == alphabetical,
                    child: KubaButton(
                      label: label,
                      squared: true,
                      dense: true,
                      tone: _alphabetical == alphabetical
                          ? KubaButtonTone.secondary
                          : KubaButtonTone.outline,
                      onPressed: () =>
                          setState(() => _alphabetical = alphabetical),
                    ),
                  ),
              ],
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surfaceRaised,
              borderRadius: AppRadius.brLg,
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                for (final (i, row) in rows.indexed) ...[
                  if (i > 0) const Divider(height: 1, color: AppColors.border),
                  _row(l10n, row.rank, row.student),
                ],
              ],
            ),
          ),
          Text(
            l10n.crsEvTallyRule,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textMutedAa,
            ),
          ),
        ],
      ),
      actions: [
        KubaButton(
          label: MaterialLocalizations.of(context).closeButtonLabel,
          tone: KubaButtonTone.outline,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget _row(AppLocalizations l10n, int? rank, MoyenneEleve student) =>
      Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm + AppSpacing.xs / 2,
        ),
        child: MergeSemantics(
          child: Row(
            spacing: AppSpacing.md,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: AppDimensions.crsRankWidth,
                ),
                child: Text(
                  rank == null ? '—' : '$rank',
                  textAlign: TextAlign.end,
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              PersonAvatar(
                firstName: student.firstName,
                lastName: student.lastName,
                personId: student.studentId,
                size: AvatarSize.sm,
                studentPhotoOf: student.studentId,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      PersonNameFormat.full(
                        lastName: student.lastName,
                        surname: student.middleName,
                        firstName: student.firstName,
                      ),
                      style: AppTypography.titleSmall,
                    ),
                    Text(
                      _detail(l10n, student),
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textMutedAa,
                      ),
                    ),
                  ],
                ),
              ),
              PercentPill(percent: student.moyenne),
            ],
          ),
        ),
      );

  /// D'où vient la moyenne : la cote du bulletin, ou les notes comptées.
  String _detail(AppLocalizations l10n, MoyenneEleve student) {
    if (student.statut != null && student.moyenne == null) {
      return l10n.crsEvTallyAbsent;
    }
    if (student.coteSaisie) return l10n.crsEvTallyCote;
    final (:counted, :excused, :expected) = widget.period.tallyOf(
      student.studentId,
      widget.today,
    );
    final tally = l10n.crsEvTally(counted, expected);
    return [
      counted + excused < expected ? l10n.crsEvTallyProvisional(tally) : tally,
      if (excused > 0) l10n.crsEvTallyExcused(excused),
    ].join(' · ');
  }
}
