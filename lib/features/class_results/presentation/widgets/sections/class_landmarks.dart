import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/common/class_student_avatar.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_hover_lift.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_landmarks.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frame.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les trois repères (R6) : les élèves à regarder tout de suite. Chacun ouvre
/// sa fiche ; sans élève à montrer, la carte dit pourquoi.
class ClassLandmarks extends StatelessWidget {
  final ClassResults results;
  final ValueChanged<String> onStudent;

  const ClassLandmarks({
    super.key,
    required this.results,
    required this.onStudent,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final marks = ClassResultsLandmarks.of(results);
    final header = results.entete;
    final since = header.comparaison?.code;
    final (none, noneDetail) = header.cibleCode == null
        ? (
            l10n.rcvNoComparisonYear,
            l10n.rcvYearWhole(ResultsUnitScope.of(context)),
          )
        : (
            l10n.rcvNoComparison,
            l10n.rcvFirstStep(ResultsUnitScope.of(context)),
          );
    String points(double v) {
      final p = ResultsFormat.deltaPoints(v);
      return l10n.rtbDeltaPts(p > 0 ? '+$p' : '$p');
    }

    final near = marks.near;
    List<Widget> cards({bool tight = false}) => [
      _Card(
        icon: Icons.trending_up_rounded,
        label: l10n.rcvRise,
        ink: AppColors.rdReadyInk,
        wash: AppColors.rcvRiseWash,
        student: marks.rise?.student,
        value: marks.rise == null ? null : points(marks.rise!.value),
        detail: since == null ? '' : l10n.rcvSince(since),
        emptyTitle: since == null ? none : l10n.rcvNoRise,
        emptyDetail: since == null ? noneDetail : l10n.rcvNobodyRises(since),
        tight: tight,
        onStudent: onStudent,
      ),
      _Card(
        icon: Icons.trending_down_rounded,
        label: l10n.rcvDrop,
        ink: AppColors.rdLateInk,
        wash: AppColors.rcvDropWash,
        student: marks.drop?.student,
        value: marks.drop == null ? null : points(marks.drop!.value),
        detail: since == null ? '' : l10n.rcvSince(since),
        emptyTitle: since == null ? none : l10n.rcvNoDrop,
        emptyDetail: since == null ? noneDetail : l10n.rcvNobodyDrops(since),
        tight: tight,
        onStudent: onStudent,
      ),
      _Card(
        icon: Icons.track_changes_rounded,
        label: l10n.rcvNear,
        ink: AppColors.rdAlmostInk,
        wash: AppColors.rcvNearWash,
        student: near?.student,
        // Arrondi vers le bas : 49,6 ne se lit pas « 50 % » sous le seuil.
        value: near == null ? null : l10n.rclPercent('${near.value.floor()}'),
        detail: near == null
            ? ''
            : l10n.rcvToPass((header.seuil - near.value).floor()),
        emptyTitle: l10n.rcvNoneUnder,
        emptyDetail: l10n.rcvAllPass,
        tight: tight,
        onStudent: onStudent,
      ),
    ];
    if (ResultsHeroFrame.isNarrow(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: cards(),
      );
    }
    return LayoutBuilder(
      builder: (context, box) => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            for (final card in cards(
              tight: box.maxWidth < AppBreakpoints.classLandmarksAvatarMin,
            ))
              Expanded(child: card),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color ink;
  final Color wash;
  final ClassResultsStudent? student;
  final String? value;
  final String detail;
  final String emptyTitle;
  final String emptyDetail;

  /// Carte étroite : le titre sur toute la largeur, et pas de photo.
  final bool tight;
  final ValueChanged<String> onStudent;

  const _Card({
    required this.icon,
    required this.label,
    required this.ink,
    required this.wash,
    required this.student,
    required this.value,
    required this.detail,
    required this.emptyTitle,
    required this.emptyDetail,
    required this.tight,
    required this.onStudent,
  });

  @override
  Widget build(BuildContext context) {
    final student = this.student;
    final radius = BorderRadius.circular(AppDimensions.rdCardRadius);
    return EtHoverLift(
      borderRadius: radius,
      builder: (context, hovered) => Semantics(
        button: student != null,
        child: Material(
          color: AppColors.surfaceRaised,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: const BorderSide(color: AppColors.rdNeutralCell),
          ),
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [wash, AppColors.surfaceRaised],
                stops: const [0, 0.6],
              ),
            ),
            child: InkWell(
              onTap: student == null
                  ? null
                  : () => onStudent(student.studentId),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppDimensions.rcvLandmark - 2,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppDimensions.rdFriseGap,
                  ),
                  child: _content(student),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(ClassResultsStudent? student) {
    final body = Row(
      children: [
        if (student != null && !tight) ...[
          ClassStudentAvatar(
            identity: student.identite,
            size: AppDimensions.rcvLandmarkAvatar,
          ),
          const SizedBox(width: AppSpacing.md),
        ],
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!tight) _title(),
              Text(
                student?.identite.fullName ?? emptyTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.titleSmall.copyWith(
                  color: AppColors.bleuProfond,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                student == null ? emptyDetail : detail,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
        if (value != null) ...[
          const SizedBox(width: AppSpacing.sm),
          Text(
            value!,
            style: AppTypography.titleLarge.copyWith(
              color: ink,
              fontFamily: AppTypography.rdTab.fontFamily,
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
            ),
          ),
        ],
      ],
    );
    if (!tight) return body;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [_title(), body],
    );
  }

  Widget _title() => Row(
    children: [
      Icon(icon, size: AppDimensions.rdStateIcon, color: ink),
      const SizedBox(width: AppSpacing.xs + 1),
      Flexible(
        child: Text(
          label,
          style: AppTypography.labelMedium.copyWith(
            color: ink,
            fontWeight: FontWeight.w600,
            letterSpacing: 0,
          ),
        ),
      ),
    ],
  );
}
