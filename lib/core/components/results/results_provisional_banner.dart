import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/components/results/results_motif.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau provisoire (spec §4.9), partagé par Résultats par classe et
/// le Palmarès : fond sable, horloge ocre, [title] en gras (« Provisoire. »
/// par défaut), les motifs du serveur, « Ouvrir la saisie ».
///
/// Une cible scellée avec des examens non rendus n'est pas provisoire : le
/// bandeau, alors purement informatif, dit combien de cours comptent 0
/// (décision du 2026-12-10), sans bouton. Un motif agrégé au périmètre
/// nomme ses classes.
class ResultsProvisionalBanner extends StatelessWidget {
  final List<ResultsMotif> motifs;

  /// La cible est provisoire (`entete.provisoire`).
  final bool provisional;

  /// « Provisoire. » si absent ; « Palmarès provisoire. » au palmarès.
  final String? title;
  final VoidCallback? onOpenEntry;

  const ResultsProvisionalBanner({
    super.key,
    required this.motifs,
    required this.provisional,
    this.title,
    this.onOpenEntry,
  });

  static List<ResultsMotif> _blocking(List<ResultsMotif> motifs) => [
    for (final m in motifs)
      if (!m.informative) m,
  ];

  static bool shows({
    required List<ResultsMotif> motifs,
    required bool provisional,
  }) =>
      (provisional && _blocking(motifs).isNotEmpty) ||
      motifs.any((m) => m.informative);

  static String _motif(AppLocalizations l10n, ResultsMotif m) {
    final text = switch (m.code) {
      ResultsMotifCode.caseNonCloturee => l10n.rclMotifNotClosed(
        m.libelle ?? '',
      ),
      ResultsMotifCode.examenIncomplet => l10n.rclMotifExamIncomplete(
        m.libelle ?? '',
        m.saisis ?? 0,
        m.total ?? 0,
      ),
      ResultsMotifCode.etapesAVenir => l10n.rclMotifStepsAhead(m.nombre ?? 0),
      ResultsMotifCode.examenNonRendu => l10n.rclMotifUnreturned(
        m.libelle ?? '',
        (m.total ?? 0) - (m.saisis ?? 0),
      ),
    };
    if (m.classes.isEmpty) return text;
    return '$text ${l10n.rclMotifClasses(m.classes.map((c) => c.classe).join(', '))}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final blocking = _blocking(motifs);
    final provisional = this.provisional && blocking.isNotEmpty;
    final body = provisional
        ? [
            // Les motifs qui rendent provisoire, puis l'information.
            for (final m in blocking) _motif(l10n, m),
            for (final m in motifs)
              if (m.informative) _motif(l10n, m),
            l10n.rclProvisionalClose,
          ].join(' ')
        : [
            for (final m in motifs)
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
              text: title ?? l10n.rclProvisionalTitle,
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
