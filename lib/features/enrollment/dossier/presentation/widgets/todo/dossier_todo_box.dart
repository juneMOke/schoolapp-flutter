import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc B · « À compléter » (R3, `pd-todo`) : encadré ocre, une ligne par
/// manque. Une ligne ouvre la section concernée (I4, M6) ; sans droit de
/// modification, l'encadré dit les manques sans lignes (G9).
class DossierTodoBox extends StatelessWidget {
  final List<DossierGap> gaps;

  /// `null` : pas de droit de modification, lignes masquées.
  final ValueChanged<DossierGap>? onGap;

  const DossierTodoBox({super.key, required this.gaps, this.onGap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onGap = this.onGap;
    final body = [
      l10n.pdTodoBody,
      if (gaps.contains(DossierGap.guardian)) l10n.pdTodoNoGuardian,
    ].join(' ');
    // Le tuteur d'abord : c'est le manque qui coupe relance et portail.
    // L'état civil (date, lieu, nationalité) tient en une carte, à la place
    // du premier de ses manques (v2.2, R16).
    final civil = gaps.where((g) => g.isCivilStatus).firstOrNull;
    final ordered = [
      if (gaps.contains(DossierGap.guardian)) DossierGap.guardian,
      for (final g in gaps)
        if (g != DossierGap.guardian && (!g.isCivilStatus || g == civil)) g,
    ];
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.gestureWarnSoft,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: PdTones.line(AppColors.warning)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: PdDim.todoIcon,
                height: PdDim.todoIcon,
                decoration: const BoxDecoration(
                  color: AppColors.warning,
                  borderRadius: AppRadius.brSm,
                ),
                child: const Icon(
                  Icons.error_outline_rounded,
                  size: PdDim.sectionGlyph,
                  color: AppColors.textOnDark,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  l10n.pdTodoTitle,
                  style: AppTypography.titleMedium.copyWith(
                    fontFamily: AppTypography.displayMedium.fontFamily,
                    color: AppColors.bleuProfond,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            body,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.warningInk,
            ),
          ),
          if (onGap != null)
            for (final gap in ordered) ...[
              const SizedBox(height: AppSpacing.sm),
              _GapRow(gap: gap, onTap: () => onGap(gap)),
            ],
        ],
      ),
    );
  }
}

/// M6 : au survol, la ligne glisse de 3 px, prend un fond or pâle et une
/// ombre ; au toucher, la page défile jusqu'à la section (côté page).
class _GapRow extends StatefulWidget {
  final DossierGap gap;
  final VoidCallback onTap;

  const _GapRow({required this.gap, required this.onTap});

  @override
  State<_GapRow> createState() => _GapRowState();
}

class _GapRowState extends State<_GapRow> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final reduce = etReduceMotion(context);
    final gap = widget.gap;
    final duration = reduce ? Duration.zero : AppMotion.fast;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: duration,
        transform: Matrix4.translationValues(
          _hover && !reduce ? PdDim.todoSlide : 0,
          0,
          0,
        ),
        decoration: BoxDecoration(
          color: _hover
              ? PdTones.faint(AppColors.orDoux)
              : AppColors.surfaceRaised,
          borderRadius: AppRadius.brMd,
          border: Border.all(color: PdTones.line(AppColors.warning)),
          boxShadow: _hover
              ? const [
                  BoxShadow(
                    color: AppColors.gestureShadow,
                    offset: Offset(0, PdDim.restShadowY),
                    blurRadius: PdDim.restShadowBlur,
                  ),
                ]
              : const [],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: AppRadius.brMd,
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Container(
                    width: PdDim.todoIcon,
                    height: PdDim.todoIcon,
                    decoration: BoxDecoration(
                      color: PdTones.soft(gap.tone),
                      borderRadius: AppRadius.brSm,
                    ),
                    child: Icon(
                      gap.isCivilStatus ? Icons.grid_view_outlined : gap.icon,
                      size: PdDim.sectionGlyph,
                      color: gap.tone,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          gap.isCivilStatus
                              ? l10n.pdTodoComplete(l10n.pdGapCivilStatus)
                              : gap.action(l10n),
                          style: AppTypography.bodyMedium.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (!gap.isCivilStatus)
                          Text(
                            gap.hint(l10n),
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: PdDim.sectionGlyph,
                    color: AppColors.warningInk,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
