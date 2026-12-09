import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/common/results_hover.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/common/results_bits.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une ligne de la suite du classement, sous le podium (maquette) : rang en
/// grand et gris (« 4e », les ex æquo partagent le leur), nom, classe, puis
/// l'écart et le pourcentage entier à la teinte de la moyenne. Un filet
/// sépare les lignes. Les listes des modales gardent `ResultsStudentRow`.
class ResultsBestRow extends StatelessWidget {
  final ResultsStudent student;
  final int seuil;
  final bool showClass;

  const ResultsBestRow({
    super.key,
    required this.student,
    required this.seuil,
    required this.showClass,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => _row(
      context,
      stacked: constraints.maxWidth < AppDimensions.rtbBestRowStackMax,
    ),
  );

  /// Étroite (téléphone), l'écart passe sous le pourcentage : le nom garde
  /// sa place.
  Widget _row(BuildContext context, {required bool stacked}) {
    final l10n = AppLocalizations.of(context)!;
    final place = student.place;
    final delta = student.deltaPts;
    final classe = showClass ? student.classe : null;
    final pct = Text(
      '${ResultsFormat.whole(student.pourcentage)}%',
      style: AppTextStyles.bodyStrong.copyWith(
        color: ResultsFormat.tone(student.pourcentage, seuil),
        fontWeight: FontWeight.w700,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    return ResultsHover(
      builder: (context, hovered) => AnimatedContainer(
        duration: resultsMotion(context) ? AppMotion.fast : Duration.zero,
        constraints: const BoxConstraints(
          minHeight: AppDimensions.minTouchTarget,
        ),
        padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.spacingS + AppDimensions.spacingXS / 2,
          horizontal: AppDimensions.spacingS,
        ),
        decoration: BoxDecoration(
          color: hovered ? AppColors.rtbHoverWash : AppColors.surfaceRaised,
          border: const Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: AppDimensions.rtbBestRankColumn,
              child: Text(
                place == null ? '—' : l10n.rtbPlace(place),
                style: AppTextStyles.bodyStrong.copyWith(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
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
                  if (classe != null && classe.isNotEmpty)
                    Text(
                      classe,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                ],
              ),
            ),
            if (delta != null && !stacked) ...[
              const SizedBox(width: AppDimensions.spacingS),
              ResultsDeltaChip(delta: delta),
            ],
            const SizedBox(width: AppDimensions.spacingM),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                pct,
                if (delta != null && stacked) ResultsDeltaChip(delta: delta),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
