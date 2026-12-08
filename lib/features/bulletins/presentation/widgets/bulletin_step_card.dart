import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/scellement.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une étape (ou période) : son nom, son état en pastille, une ligne de
/// détail. Un appui la choisit pour la liste.
class BulletinStepCard extends StatelessWidget {
  final BulletinUnite unite;
  final bool selected;

  /// La prochaine étape à clôturer (par étape seulement).
  final bool next;

  /// Le numéro de l'étape d'avant, pour « Après l'étape n ».
  /// La case d'avant, pour dire ce qu'une case « Pas encore » attend.
  final BulletinUnite? previous;

  /// L'effectif de la classe, pour « n / effectif » d'une étape partielle.
  final int effectif;

  /// La génération qui tourne pour cette case : (faits, total).
  final (int, int)? running;
  final VoidCallback onTap;

  const BulletinStepCard({
    super.key,
    required this.unite,
    required this.selected,
    required this.next,
    required this.effectif,
    required this.onTap,
    this.previous,
    this.running,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (badge, soft, ink) = _badge(l10n);
    final sealed = unite.scellement.scelle;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: sealed ? AppColors.blancCasse : AppColors.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.brCard,
          side: BorderSide(
            color: selected ? AppColors.bleuProfond : AppColors.border,
            width: selected ? AppDimensions.bulletinsSelectedBorder : 1,
          ),
        ),
        child: InkWell(
          borderRadius: AppRadius.brCard,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      Text(
                        BulletinsFormat.unite(l10n, unite),
                        style: AppTypography.titleSmall.copyWith(
                          color: AppColors.bleuProfond,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      _Pill(label: badge, soft: soft, ink: ink),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _detail(l10n),
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  (String, Color, Color) _badge(AppLocalizations l10n) => running != null
      ? (
          l10n.bulletinsBadgeRunning,
          AppColors.bulletinNextSoft,
          AppColors.bulletinNextInk,
        )
      : switch (unite.scellement) {
          Scellement.complet => (
            l10n.bulletinsBadgeSealed,
            AppColors.bulletinSealedSoft,
            AppColors.bulletinSealedInk,
          ),
          Scellement.partiel => (
            l10n.bulletinsBadgePartial,
            AppColors.bulletinNextSoft,
            AppColors.bulletinNextInk,
          ),
          Scellement.aucun when next => (
            l10n.bulletinsBadgeNext,
            AppColors.bulletinNextSoft,
            AppColors.bulletinNextInk,
          ),
          Scellement.aucun => (
            l10n.bulletinsBadgeLater,
            AppColors.bulletinLaterSoft,
            AppColors.bulletinLaterInk,
          ),
        };

  String _detail(AppLocalizations l10n) => switch (running) {
    (final done, final total) => l10n.bulletinsDetailRunning(done, total),
    null => _sealedDetail(l10n),
  };

  String _sealedDetail(AppLocalizations l10n) => switch (unite.scellement) {
    Scellement.complet => l10n.bulletinsDetailSealed(unite.bulletinsScelles),
    Scellement.partiel => l10n.bulletinsDetailPartial(
      unite.bulletinsScelles,
      effectif,
    ),
    Scellement.aucun when next => l10n.bulletinsDetailNext,
    Scellement.aucun => switch (previous) {
      final p? when p.etape => l10n.bulletinsDetailLater(p.numero),
      final p? => l10n.bulletinsDetailLaterPeriod(
        BulletinsFormat.unite(l10n, p),
      ),
      _ => l10n.bulletinsDetailOpen,
    },
  };
}

class _Pill extends StatelessWidget {
  final String label;
  final Color soft;
  final Color ink;

  const _Pill({required this.label, required this.soft, required this.ink});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: soft, borderRadius: AppRadius.brPill),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      child: Text(
        label,
        style: AppTypography.labelSmall.copyWith(
          color: ink,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}
