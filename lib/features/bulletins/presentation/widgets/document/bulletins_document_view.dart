import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_pdf_preview.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletin_document_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_rows.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/document/bulletins_editions_list.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/list/bulletins_row_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/resultats/presentation/helpers/resultats_support.dart';
import 'package:school_app_flutter/features/resultats/presentation/widgets/states/resultats_results_error_state.dart';

/// La page d'un bulletin (spec §4.7) : retour à la classe, l'élève
/// précédent ou suivant dans l'ordre de la liste, la remise, l'impression,
/// le document lui-même ; arrive par la droite.
class BulletinsDocumentView extends StatelessWidget {
  final String classe;
  final String? niveau;
  final List<BulletinRow> rows;
  final BulletinRow row;
  final VoidCallback onBack;
  final ValueChanged<BulletinRow> onGo;
  final VoidCallback onPrint;
  final bool printing;

  /// `null` : pas le droit, ou rien à faire pour ce bulletin.
  final VoidCallback? onDeliver;
  final VoidCallback? onCancelDelivery;
  final bool delivering;
  final VoidCallback onRetry;

  const BulletinsDocumentView({
    super.key,
    required this.classe,
    required this.niveau,
    required this.rows,
    required this.row,
    required this.onBack,
    required this.onGo,
    required this.onPrint,
    required this.onDeliver,
    required this.onCancelDelivery,
    required this.onRetry,
    this.printing = false,
    this.delivering = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final index = rows.indexWhere((r) => r.key == row.key);
    final previous = index > 0 ? rows[index - 1] : null;
    final next = index >= 0 && index < rows.length - 1 ? rows[index + 1] : null;
    final nav = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: l10n.bulletinsPrevious,
          onPressed: previous == null ? null : () => onGo(previous),
          icon: const Icon(Icons.chevron_left),
        ),
        Text(
          l10n.bulletinsPosition(index + 1, rows.length),
          style: AppTextStyles.bodyStrong.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        IconButton(
          tooltip: l10n.bulletinsNext,
          onPressed: next == null ? null : () => onGo(next),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
    final actions = Wrap(
      spacing: AppDimensions.spacingS,
      runSpacing: AppDimensions.spacingS,
      children: [
        if (onDeliver != null)
          EteeloButton.success(
            label: l10n.bulletinsMarkDelivered,
            icon: Icons.check,
            fullWidth: false,
            isLoading: delivering,
            onPressed: onDeliver,
          ),
        if (onCancelDelivery != null)
          EteeloButton.ghost(
            label: l10n.bulletinsCancelDelivery,
            icon: Icons.undo,
            fullWidth: false,
            onPressed: delivering ? null : onCancelDelivery,
          ),
        EteeloButton.primary(
          label: l10n.bulletinsPrintOne,
          icon: Icons.print_outlined,
          fullWidth: false,
          isLoading: printing,
          onPressed: onPrint,
        ),
      ],
    );
    return ResultsSlideIn(
      fromStart: false,
      child: Container(
        decoration: ResultsPanel.decoration(
          radius: AppDimensions.rtbBannerRadius,
        ),
        padding: const EdgeInsets.all(AppDimensions.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: AppDimensions.spacingS,
              children: [
                EteeloButton.ghost(
                  label: l10n.bulletinsBackToClass(classe),
                  icon: Icons.arrow_back,
                  fullWidth: false,
                  onPressed: onBack,
                ),
                nav,
              ],
            ),
            const SizedBox(height: AppDimensions.spacingS),
            LayoutBuilder(
              builder: (context, constraints) {
                final heading = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      [row.nom, ?row.prenom].join(' '),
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
                          [
                            row.scelle
                                ? l10n.bulletinsOfficial
                                : l10n.bulletinsProvisional,
                            ?niveau,
                            l10n.bulletinsClassLabel(classe),
                          ].join(' · '),
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        BulletinsStatePill(row: row),
                      ],
                    ),
                  ],
                );
                // Les actions à côté du titre au poste seulement : plus étroit,
                // deux boutons pleins écraseraient le nom de l'élève.
                if (constraints.maxWidth < AppBreakpoints.classResultsFullMin) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      heading,
                      const SizedBox(height: AppDimensions.spacingM),
                      actions,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: heading),
                    const SizedBox(width: AppDimensions.spacingM),
                    Flexible(child: actions),
                  ],
                );
              },
            ),
            const SizedBox(height: AppDimensions.spacingM),
            _Document(onRetry: onRetry),
            BlocBuilder<BulletinDocumentCubit, BulletinDocumentState>(
              buildWhen: (p, c) => p.editions != c.editions,
              builder: (context, state) => state.editions.length < 2
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(
                        top: AppDimensions.spacingM,
                      ),
                      child: BulletinsEditionsList(
                        bulletinId: row.bulletin!.id,
                        editions: state.editions,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Document extends StatelessWidget {
  final VoidCallback onRetry;

  const _Document({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final height =
        (MediaQuery.sizeOf(context).height *
                AppDimensions.bulletinsDocumentHeightShare)
            .clamp(AppDimensions.bulletinsDocumentMinHeight, double.infinity);
    return BlocBuilder<BulletinDocumentCubit, BulletinDocumentState>(
      buildWhen: (p, c) =>
          p.status != c.status || p.document != c.document || p.key != c.key,
      builder: (context, state) {
        final document = state.document;
        return switch (state.status) {
          BulletinDocumentStatus.ready when document != null => SizedBox(
            height: height,
            child: EteeloPdfPreview(
              key: ValueKey(document.fileName),
              bytes: document.bytes,
              fileName: document.fileName,
            ),
          ),
          // Les états partagés : un 403 ne propose jamais « Réessayer ».
          BulletinDocumentStatus.failure => ResultatsResultsErrorState(
            type: state.error,
            onRetry: onRetry,
            onReconnect: () =>
                context.read<AuthBloc>().add(const AuthLogoutRequested()),
            onContactAdmin: resultatsContactSupport,
          ),
          _ => EteeloSkeletonBox(height: height),
        };
      },
    );
  }
}
