import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/common/results_bits.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/common/results_student_row.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les meilleurs élèves (spec §4.6) : podium 2-1-3 pour les trois premiers
/// (empilé 1-2-3 sur téléphone), puis la suite du classement sur deux
/// colonnes. Même moyenne, même rang : la liste peut dépasser dix.
class ResultsPodium extends StatelessWidget {
  final List<ResultsStudent> students;
  final bool showClass;

  const ResultsPodium({
    super.key,
    required this.students,
    required this.showClass,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (students.isEmpty) {
      return Text(
        l10n.rtbBestEmpty,
        style: AppTextStyles.body.copyWith(color: AppColors.textMuted),
      );
    }
    final top = students.take(3).toList();
    final rest = students.skip(3).toList();
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < AppBreakpoints.detailCompactMax;
        final podium = compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, s) in top.indexed)
                    Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppDimensions.spacingS,
                      ),
                      child: _Step(
                        student: s,
                        medal: i,
                        showClass: showClass,
                        compact: true,
                      ),
                    ),
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final i in [1, 0, 2])
                    if (i < top.length)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.spacingXS,
                          ),
                          child: EteeloEntrance(
                            index: i,
                            child: _Step(
                              student: top[i],
                              medal: i,
                              showClass: showClass,
                              compact: false,
                            ),
                          ),
                        ),
                      )
                    else
                      const Spacer(),
                ],
              );
        final columns = compact ? 1 : 2;
        final perColumn = (rest.length / columns).ceil();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            podium,
            if (rest.isNotEmpty) ...[
              const SizedBox(height: AppDimensions.spacingM),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var c = 0; c < columns; c++) ...[
                    if (c > 0) const SizedBox(width: AppDimensions.spacingL),
                    Expanded(
                      child: Column(
                        children: [
                          for (final s
                              in rest.skip(c * perColumn).take(perColumn))
                            ResultsStudentRow(student: s, showClass: showClass),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Step extends StatelessWidget {
  final ResultsStudent student;
  final int medal;
  final bool showClass;
  final bool compact;

  const _Step({
    required this.student,
    required this.medal,
    required this.showClass,
    required this.compact,
  });

  static const _medals = [
    (AppColors.rtbGold, AppColors.rtbGoldFrom, AppColors.rtbGoldTo),
    (AppColors.rtbSilver, AppColors.rtbSilverFrom, AppColors.rtbSilverTo),
    (AppColors.rtbBronze, AppColors.rtbBronzeFrom, AppColors.rtbBronzeTo),
  ];

  String get _initials {
    final parts = [
      student.nom,
      student.prenom ?? student.postnom ?? '',
    ].where((p) => p.trim().isNotEmpty);
    return parts.map((p) => p.trim()[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (ink, from, to) = _medals[medal.clamp(0, 2)];
    final place = student.place ?? medal + 1;
    final avatar = Stack(
      clipBehavior: Clip.none,
      children: [
        CircleAvatar(
          radius: AppDimensions.rtbPodiumAvatar / 2,
          backgroundColor: ink,
          child: Text(
            _initials,
            style: AppTextStyles.avatarInitials.copyWith(
              color: AppColors.textOnDark,
            ),
          ),
        ),
        Positioned(
          right: -AppDimensions.spacingXS,
          bottom: -AppDimensions.spacingXS,
          child: Container(
            width: AppDimensions.rtbPodiumBadge,
            height: AppDimensions.rtbPodiumBadge,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.surfaceRaised,
              shape: BoxShape.circle,
              border: Border.all(
                color: ink,
                width: AppDimensions.rtbRankMarker,
              ),
            ),
            child: Text(
              student.exAequo ? l10n.rtbPlaceTied(place) : '$place',
              style: AppTextStyles.badge.copyWith(color: ink),
            ),
          ),
        ),
      ],
    );
    final where = showClass
        ? [student.classe, student.niveau].whereType<String>().join(' · ')
        : null;
    final texts = Column(
      crossAxisAlignment: compact
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Text(
          student.fullName,
          textAlign: compact ? TextAlign.start : TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.bodyStrong.copyWith(
            color: AppColors.bleuProfond,
          ),
        ),
        if (where != null && where.isNotEmpty)
          Text(
            where,
            textAlign: compact ? TextAlign.start : TextAlign.center,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
      ],
    );
    final score = Column(
      crossAxisAlignment: compact
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${ResultsFormat.precise(student.pourcentage)} %',
          style: AppTextStyles.sectionTitle.copyWith(
            color: AppColors.bleuProfond,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (student.deltaPts != null) ...[
          const SizedBox(height: AppDimensions.spacingXS),
          ResultsDeltaChip(delta: student.deltaPts!),
        ],
      ],
    );
    return Container(
      constraints: BoxConstraints(
        minHeight: compact
            ? 0
            : AppDimensions.rtbPodiumMinHeight +
                  (medal == 0
                      ? AppDimensions.rtbPodiumStep * 2
                      : medal == 1
                      ? AppDimensions.rtbPodiumStep
                      : 0),
      ),
      padding: const EdgeInsets.all(
        AppDimensions.spacingM - AppDimensions.spacingXS,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [from, to],
        ),
        borderRadius: BorderRadius.circular(AppDimensions.rtbGroupRadius),
        border: Border.all(color: ink.withValues(alpha: 0.35)),
      ),
      child: compact
          ? Row(
              children: [
                avatar,
                const SizedBox(
                  width: AppDimensions.spacingM - AppDimensions.spacingXS,
                ),
                Expanded(child: texts),
                const SizedBox(width: AppDimensions.spacingS),
                score,
              ],
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                avatar,
                const SizedBox(height: AppDimensions.spacingS),
                texts,
                const SizedBox(height: AppDimensions.spacingS),
                score,
              ],
            ),
    );
  }
}
