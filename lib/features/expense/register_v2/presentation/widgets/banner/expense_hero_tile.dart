import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_tiles.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/banner/expense_tile_face.dart';

/// Une tuile du bandeau (R2) : un compteur **et** un filtre.
class ExpenseHeroTile extends StatelessWidget {
  final ExpenseTile tile;
  final ExpenseTileTotals? totals;
  final String detail;
  final bool active;
  final VoidCallback? onTap;

  const ExpenseHeroTile({
    super.key,
    required this.tile,
    required this.totals,
    required this.detail,
    required this.active,
    required this.onTap,
  });

  static (IconData, Color) look(ExpenseTile tile) => switch (tile) {
    ExpenseTile.disbursed => (
      Icons.payments_outlined,
      AppColors.depTileDisbursed,
    ),
    ExpenseTile.toPay => (Icons.how_to_reg_outlined, AppColors.depTileToPay),
    ExpenseTile.pending => (Icons.schedule, AppColors.depTilePending),
    ExpenseTile.toVisa ||
    ExpenseTile.flagged => (Icons.approval_outlined, AppColors.depTileToVisa),
  };

  @override
  Widget build(BuildContext context) {
    final (icon, edge) = look(tile);
    return ExpenseTileFace(
      icon: icon,
      edge: edge,
      label: ExpenseRegisterLabels.tile(AppLocalizations.of(context)!, tile),
      figures: ExpenseTileFigure.amounts(totals?.byCurrency),
      detail: detail,
      active: active,
      onTap: onTap,
    );
  }
}
