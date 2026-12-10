import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_address.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_frise_data.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/header/results_breadcrumb.dart';
import 'package:school_app_flutter/core/components/results/results_frise_view.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/header/results_pickers.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/header/results_provisional_note.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau (spec §4.1) : quoi, quand, où — fil du périmètre, titre,
/// boutons Palmarès et Clôturer, listes de temps et de périmètre, frise de
/// l'année, et la note « Provisoire » quand les chiffres bougent encore.
class ResultsHeaderBand extends StatelessWidget {
  final ResultsDashboard dashboard;
  final ResultsScopeCatalog catalog;
  final ValueChanged<ResultsQuestion> onAsk;
  final VoidCallback onPalmares;

  /// « Clôturer P5 » : `null` sans droit ou sans période à clore.
  final String? closeCode;
  final VoidCallback? onGoToClosure;

  const ResultsHeaderBand({
    super.key,
    required this.dashboard,
    required this.catalog,
    required this.onAsk,
    required this.onPalmares,
    this.closeCode,
    this.onGoToClosure,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final header = dashboard.entete;
    final question = header.question;
    final mixed = header.rythmesMixtes;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < AppBreakpoints.detailCompactMax;
        final actions = Wrap(
          spacing: AppDimensions.spacingS,
          runSpacing: AppDimensions.spacingS,
          children: [
            FilledButton.icon(
              onPressed: onPalmares,
              icon: const Icon(Icons.emoji_events_outlined),
              label: Text(l10n.rtbPalmares),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.orDoux,
                foregroundColor: AppColors.bleuProfond,
                minimumSize: const Size(0, AppDimensions.minTouchTarget),
                textStyle: AppTextStyles.action,
              ),
            ),
            // Une classe choisie : sa page Résultats par classe, sur la
            // même cible (I14).
            if (question.scope == ResultsScope.classroom &&
                question.scopeId != null &&
                PermissionGate.allowsAccess(
                  context,
                  const ModuleAccess([Perm.academicsResultRead]),
                ))
              OutlinedButton.icon(
                onPressed: () => context.go(
                  Uri(
                    path: AppRoutesNames.homeSubMenuPath(
                      MenuConstants.resultatsClasseId,
                    ),
                    queryParameters: {
                      ClassResultsAddress.classParam: question.scopeId!,
                      ClassResultsAddress.cibleParam: header.cibleKey,
                    },
                  ).toString(),
                ),
                icon: const Icon(Icons.groups_outlined),
                label: Text(l10n.rclOpenClassDetail),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.bleuProfond,
                  minimumSize: const Size(0, AppDimensions.minTouchTarget),
                  side: const BorderSide(color: AppColors.rtbOutlineButton),
                  textStyle: AppTextStyles.action,
                ),
              ),
            if (closeCode != null && onGoToClosure != null)
              OutlinedButton.icon(
                onPressed: onGoToClosure,
                icon: const Icon(Icons.lock_outline),
                label: Text(l10n.rtbCloseCode(closeCode!)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.bleuProfond,
                  minimumSize: const Size(0, AppDimensions.minTouchTarget),
                  side: const BorderSide(color: AppColors.rtbOutlineButton),
                  textStyle: AppTextStyles.action,
                ),
              ),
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
              l10n.rtbHeaderTitle(header.scopeLibelle, header.cibleLibelle),
              style: AppTextStyles.pageTitle.copyWith(
                color: AppColors.bleuProfond,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingXS),
            Text(
              header.provisoire
                  ? l10n.rtbHeaderRankedProvisional(
                      header.elevesClasses,
                      header.effectif,
                    )
                  : l10n.rtbHeaderRankedFinal(
                      header.elevesClasses,
                      header.effectif,
                    ),
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
              ),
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
                    actions,
                  ],
                ),
              const SizedBox(height: AppDimensions.spacingM),
              ResultsPickers.ofDashboard(
                dashboard: dashboard,
                catalog: catalog,
                question: question,
                onAsk: onAsk,
              ),
              if (!header.vide)
                for (final frise in dashboard.frises) ...[
                  const SizedBox(height: AppDimensions.spacingM),
                  ResultsFriseView(
                    groups: ResultsFriseData.groupsOf(l10n, frise),
                    flat: frise.isFlat,
                    selectedKey: header.cibleKey,
                    caption: mixed ? _captionOf(frise) : null,
                    // Rythme mixte à l'école : l'année seule est offerte ;
                    // la frise se lit, elle ne se touche pas.
                    onPick: mixed
                        ? null
                        : (key) => onAsk(question.withCible(key)),
                  ),
                ],
              if (header.provisoire && !header.vide)
                EteeloEntrance(
                  index: 6,
                  child: Padding(
                    padding: const EdgeInsets.only(top: AppDimensions.spacingM),
                    child: ResultsProvisionalNote(dashboard: dashboard),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  static String _captionOf(ResultsFrise frise) =>
      frise.cycles.map((c) => c.libelle).join(' · ');
}
