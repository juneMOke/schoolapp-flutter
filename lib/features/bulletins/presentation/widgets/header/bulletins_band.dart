import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/results/results_picker_layout.dart';
import 'package:school_app_flutter/core/components/results/results_status.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/header/bulletins_next_banner.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/header/bulletins_step_strip.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau de la page (spec §4.3) : titre et état de l'étape choisie,
/// « Imprimer toute la classe », listes Cycle › Niveau › Classe, ligne
/// d'étapes, rappel de la prochaine étape à sceller.
class BulletinsBand extends StatelessWidget {
  final String classe;
  final String? niveau;
  final int effectif;
  final List<Widget> scopePickers;
  final List<BulletinUnite> unites;
  final BulletinUnite? selected;
  final ValueChanged<String> onSelect;
  final VoidCallback? onPrint;
  final bool printing;

  const BulletinsBand({
    super.key,
    required this.classe,
    required this.niveau,
    required this.effectif,
    required this.scopePickers,
    required this.unites,
    required this.selected,
    required this.onSelect,
    required this.onPrint,
    this.printing = false,
  });

  ResultsStatusLook? _badge(AppLocalizations l10n) {
    final unite = selected;
    if (unite == null) return null;
    return switch (unite.etat) {
      BulletinUniteEtat.scellee => ResultsStatusLook(
        icon: Icons.lock_outline,
        label: unite.scelleLe == null
            ? l10n.bulletinsBadgeSealed
            : l10n.bulletinsBadgeSealedOn(BulletinsFormat.day(unite.scelleLe)),
        ink: AppColors.vertSavane,
        soft: AppColors.rtbClosedSoft,
      ),
      BulletinUniteEtat.prete => ResultsStatusLook(
        icon: Icons.check_circle_outline,
        label: l10n.bulletinsBadgeReady,
        ink: AppColors.bulCompleteInk,
        soft: AppColors.bulCompleteSoft,
      ),
      _ => ResultsStatusLook(
        icon: Icons.schedule,
        label: l10n.bulletinsBadgeProvisional,
        ink: AppColors.warningInk,
        soft: AppColors.rtbCurrentSoft,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final unite = selected;
    final badge = _badge(l10n);
    final title = unite == null
        ? l10n.bulletinsBandTitleClass(classe)
        : l10n.bulletinsBandTitle(classe, BulletinsFormat.unite(l10n, unite));
    final subtitle = [
      ?niveau,
      l10n.bulletinsBandStudents(effectif),
      if (unite != null) BulletinsFormat.rempli(l10n, unite),
    ].join(' · ');
    final next = unites.prochaine;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxWidth < AppBreakpoints.classResultsCardsMax;
        final print = onPrint == null
            ? null
            : EteeloButton.primary(
                label: compact
                    ? l10n.bulletinsPrintShort
                    : l10n.bulletinsPrintClass,
                icon: Icons.print_outlined,
                fullWidth: false,
                isLoading: printing,
                onPressed: onPrint,
              );
        final heading = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: AnimatedSwitcher(
                duration: resultsMotion(context)
                    ? AppMotion.titleSwap
                    : Duration.zero,
                child: Text(
                  title,
                  key: ValueKey(title),
                  style: AppTypography.bulletinsBandTitle.copyWith(
                    color: AppColors.bleuProfond,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spacingXS),
            Wrap(
              spacing: AppDimensions.spacingS,
              runSpacing: AppDimensions.spacingXS,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  subtitle,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                if (badge != null) ResultsStatusTag(look: badge),
              ],
            ),
          ],
        );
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
              if (compact) ...[
                heading,
                if (print != null) ...[
                  const SizedBox(height: AppDimensions.spacingM),
                  Align(alignment: Alignment.centerLeft, child: print),
                ],
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: heading),
                    if (print != null) ...[
                      const SizedBox(width: AppDimensions.spacingM),
                      print,
                    ],
                  ],
                ),
              const SizedBox(height: AppDimensions.spacingM),
              ResultsPickerRow(pickers: scopePickers),
              if (unites.isNotEmpty) ...[
                const SizedBox(height: AppDimensions.spacingM),
                BulletinsStepStrip(
                  unites: unites,
                  selectedId: unite?.id,
                  onSelect: onSelect,
                  replayKey: classe,
                ),
              ],
              if (next != null && next.id != unite?.id) ...[
                const SizedBox(height: AppDimensions.spacingM),
                BulletinsNextBanner(
                  next: next,
                  onPrepare: () => onSelect(next.id),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
