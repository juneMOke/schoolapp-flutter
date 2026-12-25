import 'package:school_app_flutter/features/resultats/presentation/helpers/resultats_support.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_pdf_preview.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletin_document_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_rows.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/document/bulletins_editions_list.dart';
import 'package:school_app_flutter/features/resultats/presentation/widgets/states/resultats_results_error_state.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La page d'un bulletin (R14), à la place de la liste : l'élève et ses
/// gestes, ce que remplace un rectificatif, puis le document du serveur.
class BulletinsDocumentView extends StatelessWidget {
  final BulletinRow row;
  final Widget head;
  final VoidCallback onRetry;

  const BulletinsDocumentView({
    super.key,
    required this.row,
    required this.head,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final bulletin = row.bulletin;
    return ResultsBoardText(
      child: EtRiseIn(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            head,
            const SizedBox(height: AppSpacing.lg),
            if (bulletin?.remplace != null) ...[
              _Rectified(bulletin: bulletin!),
              const SizedBox(height: AppSpacing.md),
            ],
            _Document(onRetry: onRetry),
            if (bulletin != null)
              BlocBuilder<BulletinDocumentCubit, BulletinDocumentState>(
                buildWhen: (p, c) => p.editions != c.editions,
                builder: (context, state) => state.editions.length < 2
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.lg),
                        child: BulletinsEditionsList(
                          bulletinId: bulletin.id,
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

/// « Bulletin rectificatif R1, scellé le … Il remplace le bulletin N° … ».
class _Rectified extends StatelessWidget {
  final BulletinScelle bulletin;

  const _Rectified({required this.bulletin});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final old = bulletin.remplace!;
    final numero = bulletin.numero ?? BulletinsFormat.dash;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.rdAlertBlue,
        borderRadius: AppRadius.brMd,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.info_outline_rounded,
              size: AppDimensions.rdMedallionIcon,
              color: AppColors.bleuArdoise,
            ),
            const SizedBox(width: AppDimensions.rdFriseGap),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: l10n.bulletinsRectifiedLead(
                        bulletin.rectificatif ?? 1,
                      ),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(
                      text: l10n.bulletinsRectifiedBody(
                        BulletinsFormat.day(bulletin.scelleLe),
                        old.rectificatif == null
                            ? numero
                            : '$numero-R${old.rectificatif}',
                        BulletinsFormat.day(old.scelleLe),
                      ),
                    ),
                  ],
                ),
                style: AppTypography.resultsBannerText.copyWith(
                  color: AppColors.bleuProfond,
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
