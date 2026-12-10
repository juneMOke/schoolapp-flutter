import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/results/results_status.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_sheet.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_documents_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_format.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/header/class_results_pickers.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/header/class_results_picker_layout.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/sheet/class_results_sheet_documents.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'en-tête de la fiche : identité, mention, statut, rang, listes
/// Trimestre / Période (celles de la classe), puis les trois documents.
class ClassResultsSheetHeader extends StatelessWidget {
  final ClassResultsSheet sheet;
  final ResultsFrise frise;
  final ClassResultsDocumentKind? busy;
  final ValueChanged<String> onCible;
  final VoidCallback? onOpenEntry;

  const ClassResultsSheetHeader({
    super.key,
    required this.sheet,
    required this.frise,
    required this.busy,
    required this.onCible,
    this.onOpenEntry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final student = sheet.eleve;
    final identity = student.identite;
    final header = sheet.entete;
    final gender = ClassResultsFormat.gender(l10n, identity.genre);
    final mention = student.mention;
    final subtitle = [
      l10n.rclSheetBack(header.classe),
      ?header.niveau,
      ?gender,
    ].join(' · ');
    final tags = <Widget>[
      if (mention != null)
        ResultsStatusTag(
          look: ResultsStatusLook(
            icon: Icons.workspace_premium_outlined,
            label: ClassResultsFormat.mention(l10n, mention),
            ink: ClassResultsFormat.mentionInk(mention),
            soft: AppColors.rtbCurrentSoft,
          ),
        ),
      ResultsStatusTag(
        look: ResultsStatusLook(
          icon: header.provisoire ? Icons.schedule : Icons.lock_outline,
          label: header.provisoire
              ? l10n.rtbStatutProvisional
              : l10n.rclAverageFinal,
          ink: header.provisoire ? AppColors.warningInk : AppColors.vertSavane,
          soft: header.provisoire
              ? AppColors.rtbCurrentSoft
              : AppColors.rtbClosedSoft,
        ),
      ),
    ];
    final meta = Wrap(
      spacing: AppDimensions.spacingS,
      runSpacing: AppDimensions.spacingXS,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          subtitle,
          style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
        ),
        ...tags,
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxWidth < AppBreakpoints.classResultsCardsMax;
        return Container(
          decoration: ResultsPanel.decoration(
            radius: AppDimensions.rtbBannerRadius,
          ),
          padding: EdgeInsets.all(
            compact ? AppDimensions.spacingM : AppDimensions.spacingL,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PersonAvatar(
                    firstName: identity.prenom ?? '',
                    lastName: identity.nom,
                    personId: identity.studentId,
                    studentPhotoOf: identity.studentId,
                    size: compact
                        ? AvatarSize.lg
                        : AppDimensions.rclSheetAvatar,
                  ),
                  const SizedBox(width: AppDimensions.spacingM),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            identity.fullName,
                            style: AppTextStyles.pageTitle.copyWith(
                              color: AppColors.bleuProfond,
                            ),
                          ),
                        ),
                        if (!compact) ...[
                          const SizedBox(height: AppDimensions.spacingXS),
                          meta,
                        ],
                      ],
                    ),
                  ),
                  if (student.place != null) ...[
                    const SizedBox(width: AppDimensions.spacingS),
                    _RankCircle(
                      place: student.place!,
                      classes: student.classes,
                    ),
                  ],
                ],
              ),
              // Au téléphone, la ligne de l'élève sous la photo, sur toute
              // la largeur : une mention longue n'y déborde pas.
              if (compact) ...[
                const SizedBox(height: AppDimensions.spacingS),
                meta,
              ],
              const SizedBox(height: AppDimensions.spacingM),
              ClassResultsPickerRow(
                compactPerRow: 1,
                pickers: ClassResultsTimePickers.of(
                  context,
                  header: header,
                  frise: frise,
                  onCible: onCible,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingM),
              const Divider(height: AppDimensions.rtbDivider),
              const SizedBox(height: AppDimensions.spacingM),
              ClassResultsSheetDocuments(
                sheet: sheet,
                busy: busy,
                onOpenEntry: header.cibleStatut.isClosed ? null : onOpenEntry,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Le rang dans un cercle, « sur N » dessous.
class _RankCircle extends StatelessWidget {
  final int place;
  final int classes;

  const _RankCircle({required this.place, required this.classes});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Container(
          width: AppDimensions.rclSheetRank,
          height: AppDimensions.rclSheetRank,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: switch (place) {
              1 => AppColors.rtbGoldFrom,
              2 => AppColors.rtbSilverFrom,
              3 => AppColors.rtbBronzeFrom,
              _ => AppColors.surfaceAlt,
            },
            border: Border.all(color: AppColors.rtbCellBorder),
          ),
          child: Text(
            '$place',
            style: AppTextStyles.sectionTitle.copyWith(
              color: AppColors.bleuProfond,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.spacingXS),
        Text(
          l10n.rclOutOf(classes),
          style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
        ),
      ],
    );
  }
}
