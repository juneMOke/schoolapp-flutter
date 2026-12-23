import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_button.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_card.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_top_students.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une carte des dix premiers : « Les meilleurs » des Statistiques, et
/// l'aperçu du palmarès de la Clôture.
class ResultsTopPanel extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<ResultsStudent> students;
  final bool showClass;
  final int seuil;

  /// `null` : sans droit d'ouvrir le palmarès.
  final VoidCallback? onPalmares;

  const ResultsTopPanel({
    super.key,
    required this.title,
    required this.subtitle,
    required this.students,
    required this.showClass,
    required this.seuil,
    required this.onPalmares,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget? button({required bool short}) => onPalmares == null
        ? null
        : ResultsBoardButton(
            icon: Icons.workspace_premium_outlined,
            label: short ? l10n.rtbPalmares : l10n.rdFullRanking,
            height: AppDimensions.rdFilterHeight,
            onPressed: onPalmares,
          );
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            constraints.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        final wide = width >= AppBreakpoints.resultsRankRowMin;
        final inHead = width >= AppBreakpoints.resultsPodiumMin;
        return ResultsBoardCard(
          large: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ResultsBoardHead(
                large: true,
                icon: Icons.workspace_premium_outlined,
                ink: AppColors.terreCuite,
                soft: AppColors.rtbBronzeFrom,
                title: title,
                subtitle: subtitle,
                action: inHead ? button(short: !wide) : null,
              ),
              if (students.isEmpty)
                Text(
                  l10n.rdNoRanked,
                  style: AppTypography.resultsBannerText.copyWith(
                    color: AppColors.textMutedAa,
                  ),
                )
              else ...[
                if (inHead) const SizedBox(height: AppDimensions.rdPanelPad),
                ResultsTopStudents(
                  students: students,
                  showClass: showClass,
                  seuil: seuil,
                ),
              ],
              if (!inHead && onPalmares != null) ...[
                const SizedBox(height: AppSpacing.md),
                button(short: false)!,
              ],
            ],
          ),
        );
      },
    );
  }
}
