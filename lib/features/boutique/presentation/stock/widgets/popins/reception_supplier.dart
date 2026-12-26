import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/stock_gesture_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/v2/boutique_choice_chip.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le fournisseur : saisi, ou repris parmi ceux déjà utilisés ; puis qui
/// enregistre, et quand.
class ReceptionSupplier extends StatefulWidget {
  final StockGestureCubit cubit;

  const ReceptionSupplier({super.key, required this.cubit});

  @override
  State<ReceptionSupplier> createState() => _ReceptionSupplierState();
}

class _ReceptionSupplierState extends State<ReceptionSupplier> {
  static const _shown = 6;
  late final _name = TextEditingController(text: widget.cubit.state.supplier);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _pick(String name) {
    _name.text = name;
    widget.cubit.setSupplier(name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = widget.cubit.state;
    final typed = s.supplier.trim().toLowerCase();
    final exact = s.suppliers.any((n) => n.toLowerCase() == typed);
    // Taper réduit la liste ; un nom choisi la laisse entière.
    final names = [
      for (final n in s.suppliers)
        if (typed.isEmpty || exact || n.toLowerCase().contains(typed)) n,
    ].take(_shown);
    final author = widget.cubit.request.authorName;
    return KubaPopinCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EteeloTextInput(
            controller: _name,
            label: l10n.boutiqueStockSupplier,
            placeholder: l10n.boutiqueStockSupplierHint,
            inputFormatters: [
              LengthLimitingTextInputFormatter(AppConstants.shopNameMaxLength),
            ],
            required: true,
            onChanged: widget.cubit.setSupplier,
          ),
          if (names.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Semantics(
              container: true,
              label: l10n.boutiqueStockSupplierKnown,
              explicitChildNodes: true,
              child: Wrap(
                spacing: AppSpacing.tight,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final n in names)
                    BoutiqueChoiceChip(
                      label: n,
                      selected: n.toLowerCase() == typed,
                      onTap: () => _pick(n),
                    ),
                ],
              ),
            ),
          ],
          if (author != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.boutiqueStockReceptionStamp(
                formatLocalDay(SchoolTime.today(DateTime.now())),
                author,
              ),
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textMutedAa,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
