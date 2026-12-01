import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/money_bag_text.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/previous_arrears_repository.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/get_previous_arrears_use_case.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Reste dû — année précédente » sous les frais d'une réinscription (R21) :
/// les lignes dues, leur total, puis le total à régler. Chaque total est
/// **par devise** : un arriéré en francs ne s'ajoute jamais à un barème en
/// dollars. Sans arriéré, rien ne s'affiche ; sans barème, l'arriéré seul.
class PreviousArrearsSection extends StatefulWidget {
  final String studentId;

  /// Total de la nouvelle année, par devise (vide sans barème).
  final MoneyBag newYearTotal;

  const PreviousArrearsSection({
    super.key,
    required this.studentId,
    required this.newYearTotal,
  });

  @override
  State<PreviousArrearsSection> createState() => _PreviousArrearsSectionState();
}

class _PreviousArrearsSectionState extends State<PreviousArrearsSection> {
  PreviousArrears _arrears = PreviousArrears.none;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant PreviousArrearsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.studentId != widget.studentId) _load();
  }

  Future<void> _load() async {
    if (widget.studentId.isEmpty) return;
    final result = await getIt<GetPreviousArrearsUseCase>()(widget.studentId);
    if (!mounted) return;
    result.fold(
      // Illisible : la section se tait plutôt que d'afficher un « à jour »
      // qu'elle ne sait pas.
      (_) {},
      (arrears) => setState(() => _arrears = arrears),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_arrears.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final debt = AppTypography.bodyMedium.copyWith(color: AppColors.error);
    final grandTotal = MoneyBag.of([
      ...widget.newYearTotal.entries,
      ..._arrears.totals.entries,
    ]);
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            color: AppColors.feeStatusDueSoft,
            child: Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  size: 16,
                  color: AppColors.error,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.previousArrearsTitle,
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          for (final line in _arrears.lines)
            _Row(
              label: line.label,
              value: Text(MoneyFormat.format(line.remaining), style: debt),
            ),
          _Row(
            label: l10n.previousArrearsTotal,
            strong: true,
            value: MoneyBagText(bag: _arrears.totals, style: debt),
          ),
          if (widget.newYearTotal.entries.isNotEmpty)
            _Row(
              label: l10n.previousArrearsGrandTotal,
              strong: true,
              value: MoneyBagText(
                bag: grandTotal,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.bleuArdoise,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(
              l10n.previousArrearsNotBlocking,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final Widget value;
  final bool strong;

  const _Row({required this.label, required this.value, this.strong = false});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    ),
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: AppColors.border)),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textPrimary,
              fontWeight: strong ? FontWeight.w600 : null,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        value,
      ],
    ),
  );
}
