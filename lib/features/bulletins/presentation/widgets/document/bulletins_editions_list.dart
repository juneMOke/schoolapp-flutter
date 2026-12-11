import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_document_viewer.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_edition.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletin_document_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'historique d'un bulletin rectifié (contrat §2) : chaque pièce, son
/// numéro, sa date de scellement et son état ; une pièce remplacée s'ouvre
/// telle qu'elle a été scellée.
class BulletinsEditionsList extends StatelessWidget {
  final String bulletinId;
  final List<BulletinEdition> editions;

  const BulletinsEditionsList({
    super.key,
    required this.bulletinId,
    required this.editions,
  });

  Future<void> _open(BuildContext context, BulletinEdition edition) async {
    final l10n = AppLocalizations.of(context)!;
    final document = await context.read<BulletinDocumentCubit>().edition(
      bulletinId,
      edition,
    );
    if (!context.mounted) return;
    if (document == null) {
      AppSnackBar.showError(context, l10n.bulletinsDocumentFailed);
      return;
    }
    unawaited(
      showEteeloDocumentViewer(
        context,
        title: l10n.bulletinsEditionViewerTitle(edition.numeroImprime),
        document: document,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingM),
      decoration: BoxDecoration(
        color: AppColors.bulHelpSurface,
        borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.bulletinsEditionsTitle, style: AppTextStyles.bodyStrong),
          const SizedBox(height: AppDimensions.spacingS),
          for (final e in editions)
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: Icon(
                e.statut == BulletinEditionStatut.enVigueur
                    ? Icons.verified_outlined
                    : Icons.history,
                color: e.statut == BulletinEditionStatut.enVigueur
                    ? AppColors.vertSavane
                    : AppColors.textMuted,
              ),
              title: Text(
                e.numeroImprime,
                style: AppTextStyles.codeMuted.copyWith(
                  fontSize: AppTextStyles.body.fontSize,
                  color: AppColors.textPrimary,
                ),
              ),
              subtitle: Text(
                [
                  l10n.bulletinsEditionSealedOn(
                    BulletinsFormat.day(e.scelleLe),
                  ),
                  switch (e.statut) {
                    BulletinEditionStatut.enVigueur =>
                      l10n.bulletinsEditionCurrent,
                    BulletinEditionStatut.suspendue =>
                      l10n.bulletinsEditionSuspended,
                    BulletinEditionStatut.remplacee =>
                      l10n.bulletinsEditionReplaced,
                  },
                  ?e.motif,
                ].join(' · '),
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              trailing: e.statut == BulletinEditionStatut.enVigueur
                  ? null
                  : TextButton(
                      onPressed: () => _open(context, e),
                      child: Text(l10n.bulletinsOpenBulletin),
                    ),
            ),
        ],
      ),
    );
  }
}
