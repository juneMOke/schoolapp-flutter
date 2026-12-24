import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_family_style.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/stock_gesture_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le choix de l'article reçu ou compté. Un article hors stock n'y est pas
/// (R5).
class GestureArticleSelect extends StatelessWidget {
  final StockGestureCubit cubit;
  final String label;
  final bool enabled;

  const GestureArticleSelect({
    super.key,
    required this.cubit,
    required this.label,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return KubaPopinCard(
      child: EteeloSelectInput<String>(
        label: label,
        placeholder: l10n.boutiqueStockChooseArticle,
        minWidth: 0,
        enabled: enabled,
        items: [
          for (final a in cubit.request.shelf.countable)
            EteeloSelectItem(
              value: a.id,
              label: a.label,
              icon: BoutiqueFamilyStyle.iconOf(a.family),
              searchTerms: '${a.label} ${a.code}',
            ),
        ],
        value: cubit.state.article?.id,
        onChanged: (id) {
          if (id != null) cubit.choose(id);
        },
      ),
    );
  }
}
