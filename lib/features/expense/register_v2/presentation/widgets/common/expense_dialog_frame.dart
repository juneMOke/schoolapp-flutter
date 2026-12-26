import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_layout.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_adaptive_dialog.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_dialog_body.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Ouvre une popin Dépenses : la page derrière se voile et se floute.
Future<T?> showExpenseDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) => showEteeloAdaptiveDialog<T>(
  context: context,
  builder: builder,
  barrierDismissible: barrierDismissible,
  barrierColor: AppColors.motionScrim,
  barrierBlur: AppDimensions.motionPopinBlur,
);

/// Le cadre de toutes les popins Dépenses : centrée, au plus 92 % de la
/// fenêtre, bandeau, corps gris à cartes, pied blanc.
class ExpenseDialogFrame extends StatelessWidget {
  final double maxWidth;
  final Widget header;
  final Widget body;
  final List<Widget> actions;

  /// À gauche du pied : un lien, un total.
  final Widget? leading;

  /// Juste au-dessus du pied, toujours visible : un échec d'écriture.
  final Widget? notice;

  /// L'air au-dessus et au-dessous des boutons du pied.
  final double footPad;

  /// Ce qui enveloppe le tout, sous la fenêtre : le tampon d'un geste.
  final Widget Function(Widget child)? wrap;

  const ExpenseDialogFrame({
    super.key,
    required this.maxWidth,
    required this.header,
    required this.body,
    this.actions = const [],
    this.leading,
    this.notice,
    this.wrap,
    this.footPad = AppSpacing.sm,
  });

  static const double _share = 0.92;

  /// Au téléphone, un texte agrandi met les gestes du pied sur trois ou quatre
  /// rangs : bandeau et pied figés ne laisseraient plus rien au corps, donc
  /// tout défile ensemble.
  static double _minPinned(BuildContext context) =>
      ExpenseLayout.isPhone(context) &&
          MediaQuery.textScalerOf(context).scale(1) > 1.1
      ? double.infinity
      : AppDimensions.depDialogMinPinned;

  @override
  Widget build(BuildContext context) {
    final content = EteeloDialogBody(
      minPinnedHeight: _minPinned(context),
      header: header,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.xs,
        ),
        child: body,
      ),
      footer: [
        if (notice case final notice?)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: notice,
          ),
        if (actions.isNotEmpty || leading != null) _footer(),
      ],
    );
    return EteeloAdaptiveDialog(
      maxWidth: maxWidth,
      maxHeight: MediaQuery.sizeOf(context).height * _share,
      backgroundColor: AppColors.depDialogBody,
      clipBehavior: Clip.antiAlias,
      insetPadding: const EdgeInsets.all(AppSpacing.lg),
      child: wrap?.call(content) ?? content,
    );
  }

  Widget _footer() => Container(
    width: double.infinity,
    decoration: const BoxDecoration(
      color: AppColors.surfaceRaised,
      border: Border(top: BorderSide(color: AppColors.depDialogLine)),
    ),
    // Les boutons gardent 48 à toucher autour de leur dessin.
    padding: EdgeInsets.symmetric(
      horizontal: AppDimensions.depTilePadH,
      vertical: footPad,
    ),
    child: Wrap(
      alignment: leading == null
          ? WrapAlignment.end
          : WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      children: [
        ?leading,
        Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          children: actions,
        ),
      ],
    ),
  );
}
