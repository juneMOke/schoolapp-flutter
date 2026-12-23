import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/header/results_provisional_note.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_dashboard_sections.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_scope_filters.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'onglet « Statistiques » (R11) : les filtres, le temps choisi, puis les
/// chiffres du périmètre.
class ResultsStatsTab extends StatelessWidget {
  final ResultsDashboard dashboard;
  final ResultsScopeCatalog catalog;
  final ValueChanged<ResultsQuestion> onAsk;
  final void Function(ResultsStudentFilter filter, String title) onStudents;

  /// `null` : sans droit d'ouvrir le palmarès.
  final VoidCallback? onPalmares;
  final VoidCallback onClosure;

  const ResultsStatsTab({
    super.key,
    required this.dashboard,
    required this.catalog,
    required this.onAsk,
    required this.onStudents,
    required this.onPalmares,
    required this.onClosure,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ResultsScopeFilters(
        catalog: catalog,
        question: dashboard.entete.question,
        onAsk: onAsk,
        trailing: ResultsTimePill(dashboard: dashboard),
      ),
      const SizedBox(height: AppDimensions.rdTilePad),
      if (dashboard.entete.provisoire) ...[
        ResultsProvisionalNote(dashboard: dashboard),
        const SizedBox(height: AppDimensions.rdTilePad),
      ],
      ResultsDashboardSections(
        dashboard: dashboard,
        onAsk: onAsk,
        onPalmares: onPalmares,
        onStudents: onStudents,
        onClosure: onClosure,
      ),
    ],
  );
}

/// « 4ème période (P4) · définitif », en vert ; provisoire, en ocre.
class ResultsTimePill extends StatelessWidget {
  final ResultsDashboard dashboard;

  const ResultsTimePill({super.key, required this.dashboard});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final header = dashboard.entete;
    final code = dashboard.caseOf(header.cibleKey)?.code;
    final time = code == null || code == header.cibleLibelle
        ? header.cibleLibelle
        : '${header.cibleLibelle} ($code)';
    final (ink, soft) = header.provisoire
        ? (AppColors.rdAlmostInk, AppColors.rdAlmostSoft)
        : (AppColors.rdReadyInk, AppColors.rdReadySoft);
    return DecoratedBox(
      decoration: BoxDecoration(color: soft, borderRadius: AppRadius.brPill),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.tight,
        ),
        child: Text(
          header.provisoire ? l10n.rdProvisional(time) : l10n.rdFinal(time),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.labelMedium.copyWith(
            color: ink,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
