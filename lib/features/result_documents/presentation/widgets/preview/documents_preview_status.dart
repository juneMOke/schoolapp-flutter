import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_disclosure.dart';
import 'package:school_app_flutter/core/components/results/results_motif.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_preview.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Définitif ou provisoire, et classe par classe ce qui manque (R6).
class DocumentsPreviewStatus extends StatefulWidget {
  final ResultDocumentPreview preview;

  const DocumentsPreviewStatus({super.key, required this.preview});

  @override
  State<DocumentsPreviewStatus> createState() => _DocumentsPreviewStatusState();
}

class _DocumentsPreviewStatusState extends State<DocumentsPreviewStatus> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = widget.preview;
    final done = p.isFinal;
    final some = p.provisionalClasses > 0 && p.provisionalClasses < p.classes;
    final (title, note) = done
        ? (l10n.docFinal, l10n.docFinalNote)
        : (
            some
                ? l10n.docProvisionalSome(p.provisionalClasses, p.classes)
                : l10n.docProvisional,
            l10n.docProvisionalNote,
          );
    final ink = done ? AppColors.rdReadyInk : AppColors.rdAlmostInk;
    const radius = BorderRadius.all(
      Radius.circular(AppDimensions.docCtaRadius),
    );
    final motion = resultsMotion(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: done ? AppColors.rdReadyWash : AppColors.rdAlertOchre,
            borderRadius: radius,
            border: Border.all(
              color: done ? AppColors.rdReadyLine : AppColors.rdWarnLine,
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  button: true,
                  expanded: _open,
                  label: '$title. $note',
                  excludeSemantics: true,
                  onTap: _toggle,
                  child: InkWell(
                    onTap: _toggle,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppDimensions.docCellGap,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: AppDimensions.docStateBox,
                            height: AppDimensions.docStateBox,
                            decoration: BoxDecoration(
                              color: done
                                  ? AppColors.rdReady
                                  : AppColors.orDoux,
                              borderRadius: BorderRadius.circular(
                                AppDimensions.rdMedallionRadius,
                              ),
                            ),
                            child: Icon(
                              done
                                  ? Icons.lock_outline_rounded
                                  : Icons.schedule_rounded,
                              size: AppSpacing.lg,
                              color: AppColors.surfaceRaised,
                            ),
                          ),
                          const SizedBox(width: AppDimensions.docCellGap),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: AppTypography.resultsBannerControl
                                      .copyWith(
                                        color: ink,
                                        fontWeight: FontWeight.w700,
                                        height: 1.25,
                                      ),
                                ),
                                Text(
                                  note,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w400,
                                    height: 1.3,
                                    letterSpacing: 0,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AnimatedRotation(
                            turns: _open ? 0.5 : 0,
                            duration: motion
                                ? AppMotion.chevronTurn
                                : Duration.zero,
                            child: const Icon(
                              Icons.expand_more_rounded,
                              size: AppDimensions.rdTabIcon,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                EteeloDisclosure(
                  open: _open,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxHeight: AppDimensions.docStateDetailMax,
                    ),
                    child: SingleChildScrollView(
                      primary: false,
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        0,
                        AppSpacing.md,
                        AppDimensions.docCellGap,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final c in p.detail) _ClassLine(line: c),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (p.ignoredClasses > 0) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.docIgnored(p.ignoredClasses),
            style: AppTypography.rdMicro.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }

  void _toggle() => setState(() => _open = !_open);
}

class _ClassLine extends StatelessWidget {
  final ResultDocumentClass line;

  const _ClassLine({required this.line});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final late = line.provisional;
    final style = AppTypography.bodySmall.copyWith(
      fontWeight: FontWeight.w400,
      height: 1.3,
      letterSpacing: 0,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs - 1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              late ? Icons.schedule_rounded : Icons.lock_outline_rounded,
              size: AppDimensions.rdStateIcon,
              color: late ? AppColors.orDoux : AppColors.rdReady,
            ),
          ),
          const SizedBox(width: AppSpacing.tight + 1),
          SizedBox(
            width:
                AppDimensions.docStateClass *
                MediaQuery.textScalerOf(context).scale(1),
            child: Text(
              line.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              late ? _reason(l10n, line.motifs) : l10n.docClassFinal,
              style: style.copyWith(
                color: late ? AppColors.rdAlmostInk : AppColors.rdReadyInk,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _reason(AppLocalizations l10n, List<ResultsMotif> motifs) {
    final parts = [
      for (final m in motifs)
        if (!m.informative)
          switch (m.code) {
            ResultsMotifCode.examenIncomplet =>
              m.libelle == null
                  ? l10n.docClassExamAny(m.saisis ?? 0, m.total ?? 0)
                  : l10n.docClassExam(m.libelle!, m.saisis ?? 0, m.total ?? 0),
            ResultsMotifCode.caseNonCloturee =>
              m.libelle == null
                  ? l10n.docProvisional.toLowerCase()
                  : l10n.docClassOpen(m.libelle!),
            _ => l10n.docClassAhead,
          },
    ];
    return parts.isEmpty ? l10n.docClassToSeal : parts.join(' · ');
  }
}
