import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/money/mobile_money_operator.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/bloc/cashier_collect_state.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_choice_row.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le moyen au guichet (Q5) : espèces ou mobile money. En mobile money, un
/// opérateur et la référence de la transaction (obligatoire, §2.5).
class CollectMethodPanel extends StatefulWidget {
  final CollectMethod method;
  final MobileMoneyOperator? operator;
  final String reference;
  final ValueChanged<CollectMethod> onMethod;
  final ValueChanged<MobileMoneyOperator> onOperator;
  final ValueChanged<String> onReference;

  const CollectMethodPanel({
    super.key,
    required this.method,
    required this.operator,
    required this.reference,
    required this.onMethod,
    required this.onOperator,
    required this.onReference,
  });

  @override
  State<CollectMethodPanel> createState() => _CollectMethodPanelState();
}

class _CollectMethodPanelState extends State<CollectMethodPanel> {
  late final _reference = TextEditingController(text: widget.reference);

  @override
  void dispose() {
    _reference.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final label = AppTypography.labelMedium.copyWith(
      color: AppColors.textSecondary,
    );
    final mobile = widget.method == CollectMethod.mobileMoney;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.finCollectMethod, style: label),
        const SizedBox(height: AppSpacing.xs),
        CollectChoiceRow<CollectMethod>(
          value: widget.method,
          options: [
            (CollectMethod.cash, l10n.finCollectCash),
            (CollectMethod.mobileMoney, l10n.finCollectMobile),
          ],
          onChanged: widget.onMethod,
        ),
        if (mobile) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.finCollectMobileHint,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.finCollectOperator, style: label),
          const SizedBox(height: AppSpacing.xs),
          CollectChoiceRow<MobileMoneyOperator?>(
            value: widget.operator,
            options: [
              (MobileMoneyOperator.mpesa, l10n.finCollectOpMpesa),
              (MobileMoneyOperator.orangeMoney, l10n.finCollectOpOrange),
              (MobileMoneyOperator.airtelMoney, l10n.finCollectOpAirtel),
            ],
            onChanged: (o) {
              if (o != null) widget.onOperator(o);
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          EteeloTextInput(
            controller: _reference,
            label: l10n.finCollectReference,
            required: true,
            capitalization: EteeloTextCapitalization.none,
            onChanged: widget.onReference,
          ),
        ],
      ],
    );
  }
}
