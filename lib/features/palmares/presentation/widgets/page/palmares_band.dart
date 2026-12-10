import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/components/results/results_frise_view.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/results/results_provisional_banner.dart';
import 'package:school_app_flutter/core/components/results/results_status.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_frise_data.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/header/results_breadcrumb.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/header/results_pickers.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau du palmarès (P1-P4) : titre, statut définitif ou provisoire,
/// gestes (cérémonie, impression, Excel), listes de temps et de périmètre
/// toujours visibles, frise, et le bandeau provisoire qui dit ce qui manque.
class PalmaresBand extends StatelessWidget {
  final PalmaresProclamation proclamation;
  final ResultsScopeCatalog catalog;
  final ValueChanged<ResultsQuestion> onAsk;
  final VoidCallback onPrint;
  final VoidCallback onExcel;

  /// `null` quand le périmètre n'est pas une seule classe (P17).
  final VoidCallback? onCeremony;
  final VoidCallback? onOpenEntry;

  const PalmaresBand({
    super.key,
    required this.proclamation,
    required this.catalog,
    required this.onAsk,
    required this.onPrint,
    required this.onExcel,
    this.onCeremony,
    this.onOpenEntry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scope = proclamation.entete;
    final header = scope.base;
    final question = header.question;
    final mixed = header.rythmesMixtes;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxWidth < AppBreakpoints.palmaresCompactMax;
        final actions = Wrap(
          spacing: AppDimensions.spacingS,
          runSpacing: AppDimensions.spacingS,
          children: [
            if (onCeremony != null)
              FilledButton.icon(
                onPressed: onCeremony,
                icon: const Icon(Icons.campaign_outlined),
                label: Text(l10n.rplCeremony),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.orDoux,
                  foregroundColor: AppColors.bleuProfond,
                  minimumSize: const Size(0, AppDimensions.minTouchTarget),
                  textStyle: AppTextStyles.action,
                ),
              ),
            _outlined(Icons.print_outlined, l10n.rplPrintAll, onPrint),
            _outlined(Icons.table_view_outlined, l10n.rplExcel, onExcel),
          ],
        );
        final title = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ResultsBreadcrumb(
              catalog: catalog,
              question: question,
              onAsk: onAsk,
            ),
            const SizedBox(height: AppDimensions.spacingXS),
            Text(
              l10n.rplHeaderTitle(header.scopeLibelle, header.cibleLibelle),
              style: AppTextStyles.pageTitle.copyWith(
                color: AppColors.bleuProfond,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingXS),
            Wrap(
              spacing: AppDimensions.spacingS,
              runSpacing: AppDimensions.spacingXS,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.rplHeaderCounts(
                    scope.classes,
                    header.elevesClasses,
                    header.nonClasses,
                  ),
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                ResultsStatusTag(look: _statusLook(l10n, scope.provisoire)),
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
                title,
                const SizedBox(height: AppDimensions.spacingM),
                actions,
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: title),
                    const SizedBox(width: AppDimensions.spacingM),
                    Flexible(child: actions),
                  ],
                ),
              const SizedBox(height: AppDimensions.spacingM),
              ResultsPickers(
                header: header,
                frises: proclamation.frises,
                catalog: catalog,
                question: question,
                onAsk: onAsk,
                groupOpensWhole: true,
              ),
              if (!header.vide)
                for (final frise in proclamation.frises) ...[
                  const SizedBox(height: AppDimensions.spacingM),
                  ResultsFriseView(
                    groups: ResultsFriseData.groupsOf(l10n, frise),
                    flat: frise.isFlat,
                    selectedKey: header.cibleKey,
                    caption: mixed ? _captionOf(frise) : null,
                    onPick: mixed
                        ? null
                        : (key) => onAsk(question.withCible(key)),
                  ),
                ],
              if (ResultsProvisionalBanner.shows(
                motifs: scope.motifs,
                provisional: scope.provisoire,
              ))
                EteeloEntrance(
                  index: 6,
                  child: Padding(
                    padding: const EdgeInsets.only(top: AppDimensions.spacingM),
                    child: ResultsProvisionalBanner(
                      motifs: scope.motifs,
                      provisional: scope.provisoire,
                      title: l10n.rplProvisionalTitle,
                      onOpenEntry: onOpenEntry,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  static ResultsStatusLook _statusLook(
    AppLocalizations l10n,
    bool provisional,
  ) {
    final statut = provisional
        ? ResultsStatut.provisoire
        : ResultsStatut.cloturee;
    final (ink, soft) = ResultsFormat.statutColors(statut);
    return ResultsStatusLook(
      icon: ResultsFormat.statutIcon(statut),
      label: provisional ? l10n.rplStatusProvisional : l10n.rplStatusFinal,
      ink: ink,
      soft: soft,
    );
  }

  static Widget _outlined(IconData icon, String label, VoidCallback onTap) =>
      OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.bleuProfond,
          minimumSize: const Size(0, AppDimensions.minTouchTarget),
          side: const BorderSide(color: AppColors.rtbOutlineButton),
          textStyle: AppTextStyles.action,
        ),
      );

  static String _captionOf(ResultsFrise frise) =>
      frise.cycles.map((c) => c.libelle).join(' · ');
}
