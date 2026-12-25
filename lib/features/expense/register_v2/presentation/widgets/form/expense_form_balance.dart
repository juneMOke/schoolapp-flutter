import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le solde de la caisse sous la source d'une déclaration (R9), en rouge s'il
/// ne couvre pas le montant. Il informe : l'argent est déjà sorti.
class ExpenseFormBalance extends StatefulWidget {
  final String currency;
  final int? amountInCents;
  final Future<int?> Function(String currency) read;

  const ExpenseFormBalance({
    super.key,
    required this.currency,
    required this.amountInCents,
    required this.read,
  });

  @override
  State<ExpenseFormBalance> createState() => _ExpenseFormBalanceState();
}

class _ExpenseFormBalanceState extends State<ExpenseFormBalance> {
  int? _balance;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(ExpenseFormBalance old) {
    super.didUpdateWidget(old);
    if (old.currency != widget.currency) {
      _balance = null;
      _load();
    }
  }

  Future<void> _load() async {
    final currency = widget.currency;
    final balance = await widget.read(currency);
    // Une réponse pour l'ancienne devise ne s'affiche pas sous la nouvelle.
    if (mounted && currency == widget.currency) {
      setState(() => _balance = balance);
    }
  }

  @override
  Widget build(BuildContext context) {
    final balance = _balance;
    if (balance == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final short = (widget.amountInCents ?? 0) > balance;
    final amount = MoneyFormat.compact(Money(balance, widget.currency));
    return Text(
      short ? l10n.depFormBalanceShort(amount) : l10n.depFormBalance(amount),
      style: AppTypography.bodySmall.copyWith(
        color: short ? AppColors.error : AppColors.textSecondary,
      ),
    );
  }
}
