import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_list_request.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_env.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/export/preview_paper.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/export/preview_sheet.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/export/preview_table.dart';
import 'package:school_app_flutter/features/school/domain/entities/school.dart';
import 'package:school_app_flutter/features/school/domain/entities/school_logo.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'en-tête du document : l'école et son sceau, quand on les connaît.
class ExportSchool {
  final School? school;
  final SchoolLogo? logo;

  const ExportSchool({this.school, this.logo});

  String get place => [
    school?.municipality,
    school?.city,
  ].map((v) => v?.trim() ?? '').where((v) => v.isNotEmpty).toSet().join(', ');
}

/// L'aperçu de la première classe : mêmes lignes, mêmes colonnes et même
/// ordre que le fichier du serveur.
class ExportPreview extends StatelessWidget {
  final ClassListOptions options;
  final List<BoardClass> classes;
  final ListsEnv env;
  final ExportSchool school;

  const ExportPreview({
    super.key,
    required this.options,
    required this.classes,
    required this.env,
    required this.school,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final still = etReduceMotion(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.tight,
      children: [
        Row(
          spacing: AppSpacing.sm,
          children: [
            const Icon(
              Icons.visibility_outlined,
              size: AppDimensions.detailMiniIconSize,
              color: AppColors.textSecondary,
            ),
            Expanded(
              child: Text(
                classes.length > 1
                    ? l10n.clsListPreviewOf(classes.length)
                    : l10n.clsListPreview,
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.financeInk,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: const BoxDecoration(
            color: AppColors.clsListPaperTray,
            borderRadius: AppRadius.brMd,
          ),
          child: classes.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Text(
                    l10n.clsListFailEmpty,
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                )
              : AnimatedSwitcher(
                  duration: still ? Duration.zero : AppMotion.medium,
                  child: _document(l10n, classes.first),
                ),
        ),
      ],
    );
  }

  /// Une image du document : elle garde ses proportions quel que soit le
  /// réglage de texte de l'appareil, et le lecteur d'écran la résume.
  Widget _document(AppLocalizations l10n, BoardClass classroom) {
    final table = PreviewTable.of(l10n, options, classroom);
    return Semantics(
      key: ValueKey((options, classroom.id)),
      image: true,
      label:
          '${table.title}, ${classroom.name}, '
          '${l10n.clsListDocTotal(table.rows.length)}',
      excludeSemantics: true,
      child: MediaQuery.withNoTextScaling(
        child: FittedBox(
          child: options.format == ClassListFormat.pdf
              ? PreviewPaper(
                  table: table,
                  classroom: classroom,
                  env: env,
                  school: school,
                )
              : PreviewSheet(
                  table: table,
                  classroom: classroom,
                  school: school,
                ),
        ),
      ),
    );
  }
}
