import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/common/results_bits.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une ligne d'élève : rang (« 4e », « 4e ex. »), nom, classe, écart à la
/// période comparée, pourcentage à deux décimales.
class ResultsStudentRow extends StatelessWidget {
  final ResultsStudent student;
  final bool showClass;
  final bool showDelta;

  const ResultsStudentRow({
    super.key,
    required this.student,
    this.showClass = true,
    this.showDelta = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final place = student.place;
    final where = [
      if (showClass && student.classe != null) student.classe!,
      if (showClass && student.niveau != null) student.niveau!,
    ].join(' · ');
    return LayoutBuilder(
      builder: (context, constraints) => _row(
        l10n,
        place,
        where,
        stacked: constraints.maxWidth < AppDimensions.rtbStudentRowStackMax,
      ),
    );
  }

  Widget _row(
    AppLocalizations l10n,
    int? place,
    String where, {
    required bool stacked,
  }) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.minTouchTarget,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppDimensions.spacingXS),
        child: Row(
          children: [
            SizedBox(
              width: AppDimensions.rtbRankColumn,
              child: Text(
                place == null
                    ? '—'
                    : student.exAequo
                    ? l10n.rtbPlaceTied(place)
                    : l10n.rtbPlace(place),
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: AppDimensions.spacingS),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyStrong.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (where.isNotEmpty)
                    Text(
                      where,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppDimensions.spacingS),
            _Trailing(
              pourcentage: student.pourcentage,
              delta: showDelta ? student.deltaPts : null,
              stacked: stacked,
            ),
          ],
        ),
      ),
    );
  }
}

/// Pourcentage et écart : côte à côte, ou l'écart dessous quand la ligne est
/// étroite (téléphone, colonne du podium).
class _Trailing extends StatelessWidget {
  final double? pourcentage;
  final double? delta;
  final bool stacked;

  const _Trailing({
    required this.pourcentage,
    required this.delta,
    required this.stacked,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final value = Text(
      pourcentage == null
          ? l10n.rtbUnranked
          : '${ResultsFormat.precise(pourcentage)} %',
      style: AppTextStyles.bodyStrong.copyWith(
        color: AppColors.bleuProfond,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    final d = delta;
    if (d == null) return value;
    if (stacked) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          value,
          ResultsDeltaChip(delta: d),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ResultsDeltaChip(delta: d),
        const SizedBox(width: AppDimensions.spacingS),
        value,
      ],
    );
  }
}
