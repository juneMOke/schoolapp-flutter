import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_remise_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_rows.dart';
import 'package:school_app_flutter/features/bulletins/presentation/pages/bulletins_body.dart';
import 'package:school_app_flutter/features/bulletins/presentation/pages/bulletins_feedback.dart';
import 'package:school_app_flutter/features/bulletins/presentation/pages/bulletins_unite_view.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_button.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/sheet/results_sheet_frame.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les gestes de l'aperçu : remettre (ou annuler la remise du jour), ouvrir
/// le bulletin. Un refus se lit ici : le message de la page est sous le voile.
class BulletinsPreviewFooter extends StatelessWidget {
  final BulletinRow row;

  /// Le jour du serveur : une remise s'annule le jour même.
  final DateTime today;
  final BulletinsGestures gestures;
  final bool canDeliver;

  const BulletinsPreviewFooter({
    super.key,
    required this.row,
    required this.today,
    required this.gestures,
    required this.canDeliver,
  });

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<BulletinsRemiseCubit, BulletinsRemiseState>(
        builder: (context, remise) {
          final l10n = AppLocalizations.of(context)!;
          final b = row.bulletin;
          final busy = remise.busy != null;
          final refus = b == null || !remise.ids.contains(b.id)
              ? null
              : BulletinsFeedback.refusOf(l10n, remise, b.id);
          final buttons = [
            if (canDeliver && b != null && BulletinsUniteView.deliverable(b))
              ResultsBoardButton(
                icon: Icons.check_rounded,
                label: l10n.bulletinsMarkDelivered,
                onPressed: busy ? null : () => gestures.deliver([b.id]),
              ),
            if (canDeliver &&
                b != null &&
                BulletinsUniteView.cancellable(b, today))
              ResultsBoardButton(
                icon: Icons.undo_rounded,
                label: l10n.bulletinsCancelDelivery,
                onPressed: busy ? null : () => gestures.cancelDelivery([b.id]),
              ),
            ResultsBoardButton(
              primary: true,
              icon: Icons.description_outlined,
              label: l10n.bulletinsPreviewOpen,
              onPressed: () => Navigator.of(context).pop(row),
            ),
          ];
          return ResultsSheetFooter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (refus != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        refus,
                        style: AppTypography.resultsBannerText.copyWith(
                          color: AppColors.rdLateInk,
                        ),
                      ),
                    ),
                  ),
                if (ResultsSheetFrame.isSheet(context))
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.sm,
                    children: buttons,
                  )
                else
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: buttons,
                  ),
              ],
            ),
          );
        },
      );
}
