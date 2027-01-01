import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/catalog_carry_over.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/carry_over_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/boutique_stock_text.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/stock_pill.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un catalogue vide : la Direction crée un premier article, ou reprend celui
/// de l'année passée ; la caisse, elle, attend.
class StockCatalogEmpty extends StatelessWidget {
  final String academicYearId;

  /// `null` : ce compte ne gère pas le catalogue.
  final VoidCallback? onCreate;
  final bool online;
  final ValueChanged<CatalogCarryOver> onCarried;

  const StockCatalogEmpty({
    super.key,
    required this.academicYearId,
    required this.onCreate,
    required this.online,
    required this.onCarried,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (onCreate == null) {
      return EteeloEmptyResult(
        label: l10n.boutiqueStockEmptyTitle,
        description: l10n.boutiqueStockEmptyReadOnly,
        medallionIcon: Icons.inventory_2_outlined,
        fullWidthCard: true,
      );
    }
    return BlocProvider(
      create: (_) => getIt<CarryOverCubit>()..load(),
      child: BlocBuilder<CarryOverCubit, CarryOverState>(builder: _build),
    );
  }

  Widget _build(BuildContext context, CarryOverState s) {
    final l10n = AppLocalizations.of(context)!;
    final previous = s.previous;
    final failure = s.failure;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        if (failure != null)
          StockNote.tone(
            EtTone.danger,
            text: BoutiqueStockText.failure(failure, l10n),
          ),
        EteeloEmptyResult(
          label: l10n.boutiqueStockEmptyTitle,
          description: l10n.boutiqueStockEmptyMessage,
          medallionIcon: Icons.inventory_2_outlined,
          fullWidthCard: true,
          primaryAction: EteeloButton.primary(
            label: l10n.boutiqueStockActionNew,
            icon: Icons.add_rounded,
            fullWidth: false,
            tooltip: online ? null : l10n.boutiqueStockNeedsNetwork,
            onPressed: online && !s.busy ? onCreate : null,
          ),
          secondaryAction: previous == null
              ? null
              : EteeloButton.outline(
                  label: l10n.boutiqueStockCarryAction(previous.name),
                  icon: Icons.history_rounded,
                  fullWidth: false,
                  isLoading: s.busy,
                  tooltip: online ? null : l10n.boutiqueStockNeedsNetwork,
                  onPressed: online && !s.busy ? () => _carry(context) : null,
                ),
        ),
      ],
    );
  }

  Future<void> _carry(BuildContext context) async {
    final done = await context.read<CarryOverCubit>().run(academicYearId);
    if (context.mounted && done != null) onCarried(done);
  }
}
