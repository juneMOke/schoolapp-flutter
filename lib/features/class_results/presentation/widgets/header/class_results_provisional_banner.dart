import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_header.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau provisoire (spec §4.9) : fond sable, horloge ocre,
/// « Provisoire. » en gras, les motifs du serveur, « Ouvrir la saisie ».
///
/// Un trimestre scellé avec des examens non rendus n'est pas provisoire :
/// le bandeau, alors purement informatif, dit combien de cours comptent 0
/// (décision du 2026-12-10), sans bouton.
class ClassResultsProvisionalBanner extends StatelessWidget {
  final ClassResultsHeader header;
  final VoidCallback? onOpenEntry;

  const ClassResultsProvisionalBanner({
    super.key,
    required this.header,
    this.onOpenEntry,
  });

  static bool shows(ClassResultsHeader header) =>
      (header.provisoire && header.blocking.isNotEmpty) ||
      header.unreturnedExam != null;

  static String _motif(AppLocalizations l10n, ClassResultsMotif m) =>
      switch (m.code) {
        ClassResultsMotifCode.caseNonCloturee => l10n.rclMotifNotClosed(
          m.libelle ?? '',
        ),
        ClassResultsMotifCode.examenIncomplet => l10n.rclMotifExamIncomplete(
          m.libelle ?? '',
          m.saisis ?? 0,
          m.total ?? 0,
        ),
        ClassResultsMotifCode.etapesAVenir => l10n.rclMotifStepsAhead(
          m.nombre ?? 0,
        ),
        ClassResultsMotifCode.examenNonRendu => l10n.rclMotifUnreturned(
          m.libelle ?? '',
          (m.total ?? 0) - (m.saisis ?? 0),
        ),
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provisional = header.provisoire && header.blocking.isNotEmpty;
    final body = provisional
        ? [
            // Les motifs qui rendent provisoire, puis l'information.
            for (final m in header.blocking) _motif(l10n, m),
            for (final m in header.motifs)
              if (m.informative) _motif(l10n, m),
            l10n.rclProvisionalClose,
          ].join(' ')
        : [
            for (final m in header.motifs)
              if (m.informative) _motif(l10n, m),
          ].join(' ');
    final (Color soft, Color border, Color ink, IconData icon) = provisional
        ? (
            AppColors.rtbCurrentSoft,
            AppColors.rtbCurrentBorder,
            AppColors.warningInk,
            Icons.schedule,
          )
        : (
            AppColors.surfaceAlt,
            AppColors.rtbCellBorder,
            AppColors.bleuArdoise,
            Icons.info_outline,
          );
    final text = Text.rich(
      TextSpan(
        children: [
          if (provisional) ...[
            TextSpan(
              text: l10n.rclProvisionalTitle,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.rtbGoldInk,
              ),
            ),
            const TextSpan(text: ' '),
          ],
          TextSpan(text: body),
        ],
      ),
      style: AppTextStyles.caption.copyWith(
        color: provisional ? AppColors.rtbCurrentText : AppColors.textSecondary,
      ),
    );
    final action = provisional && onOpenEntry != null
        ? EteeloButton.secondary(
            label: l10n.rclOpenEntry,
            icon: Icons.edit_outlined,
            fullWidth: false,
            onPressed: onOpenEntry,
          )
        : null;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingM,
          vertical: AppDimensions.spacingS + AppDimensions.spacingXS,
        ),
        decoration: BoxDecoration(
          color: soft,
          borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
          border: Border.all(color: border),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final inline =
                constraints.maxWidth >= AppBreakpoints.classResultsCardsMax;
            final lead = Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                    top: AppDimensions.spacingXS / 2,
                  ),
                  child: Icon(icon, size: AppDimensions.spacingM, color: ink),
                ),
                const SizedBox(width: AppDimensions.spacingS),
                Expanded(child: text),
              ],
            );
            if (action == null) return lead;
            if (inline) {
              return Row(
                children: [
                  Expanded(child: lead),
                  const SizedBox(width: AppDimensions.spacingM),
                  action,
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                lead,
                const SizedBox(height: AppDimensions.spacingS),
                action,
              ],
            );
          },
        ),
      ),
    );
  }
}
