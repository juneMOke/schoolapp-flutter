import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_payments_filter.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/helpers/fees_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une option de filtre déjà libellée (classe, rubrique).
typedef FeesFilterOption = ({String value, String label});

/// Recherche · Devise · Classe · Rubrique. Les mêmes filtres partent vers la
/// liste et vers ses deux exports. Ni caissier ni moyen de paiement : le user
/// les a écartés.
class FeesPaymentsFilters extends StatelessWidget {
  final FeesPaymentsFilter filter;
  final List<String> currencies;
  final List<FeesFilterOption> classrooms;
  final List<FeesFilterOption> feeCodes;
  final ValueChanged<FeesPaymentsFilter> onChanged;

  const FeesPaymentsFilters({
    super.key,
    required this.filter,
    required this.currencies,
    required this.classrooms,
    required this.feeCodes,
    required this.onChanged,
  });

  /// La valeur « tous » d'une liste de choix.
  static const String _all = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selectedFee = filter.feeCodes.isEmpty ? _all : filter.feeCodes.first;
    final classroom = filter.classroomId;

    return Wrap(
      spacing: AppDimensions.spacingM,
      runSpacing: AppDimensions.spacingS,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: AppDimensions.feesSearchMinWidth,
            maxWidth: AppDimensions.feesSearchMinWidth * 1.6,
          ),
          child: _Search(
            query: filter.query,
            onChanged: (q) => onChanged(filter.copyWith(query: q)),
          ),
        ),
        _select(
          label: l10n.feesFilterCurrency,
          value: filter.currency ?? _all,
          items: [
            EteeloSelectItem(value: _all, label: l10n.feesFilterAllCurrencies),
            // La devise retenue reste choisissable même absente des blocs (une
            // adresse partagée) : sinon le filtre serait actif sans se voir.
            for (final c in FeesLabels.currencyOrder.where(
              (c) => currencies.contains(c) || c == filter.currency,
            ))
              EteeloSelectItem(
                value: c,
                label: FeesLabels.currencyName(c, l10n),
              ),
          ],
          onSelected: (v) => onChanged(filter.copyWith(currency: v)),
        ),
        _select(
          label: l10n.feesFilterClassroom,
          value: classroom ?? _all,
          items: [
            EteeloSelectItem(value: _all, label: l10n.feesFilterAllClassrooms),
            for (final c in classrooms)
              EteeloSelectItem(value: c.value, label: c.label),
            if (classroom != null &&
                classroom != FeesPaymentsFilter.unassignedClassroom &&
                !classrooms.any((c) => c.value == classroom))
              EteeloSelectItem(value: classroom, label: l10n.feesFilterUnknown),
            EteeloSelectItem(
              value: FeesPaymentsFilter.unassignedClassroom,
              label: l10n.feesFilterUnassigned,
            ),
          ],
          onSelected: (v) => onChanged(filter.copyWith(classroomId: v)),
        ),
        _select(
          label: l10n.feesFilterFeeCode,
          value: selectedFee,
          items: [
            EteeloSelectItem(value: _all, label: l10n.feesFilterAllFeeCodes),
            for (final f in feeCodes)
              EteeloSelectItem(value: f.value, label: f.label),
            if (selectedFee != _all &&
                !feeCodes.any((f) => f.value == selectedFee))
              EteeloSelectItem(value: selectedFee, label: selectedFee),
          ],
          onSelected: (v) =>
              onChanged(filter.copyWith(feeCodes: v == null ? const [] : [v])),
        ),
      ],
    );
  }

  Widget _select({
    required String label,
    required String value,
    required List<EteeloSelectItem<String>> items,
    required ValueChanged<String?> onSelected,
  }) => ConstrainedBox(
    constraints: const BoxConstraints(
      minWidth: AppDimensions.feesFilterMinWidth,
      maxWidth: AppDimensions.feesFilterMinWidth * 1.4,
    ),
    child: EteeloSelectInput<String>(
      label: label,
      value: value,
      items: items,
      onChanged: (v) => onSelected(v == null || v == _all ? null : v),
    ),
  );
}

class _Search extends StatefulWidget {
  final String query;
  final ValueChanged<String> onChanged;

  const _Search({required this.query, required this.onChanged});

  @override
  State<_Search> createState() => _SearchState();
}

class _SearchState extends State<_Search> {
  late final _controller = TextEditingController(text: widget.query);
  Timer? _timer;

  @override
  void didUpdateWidget(_Search old) {
    super.didUpdateWidget(old);
    // L'adresse ou un « effacer » a changé la question : le champ suit, sauf
    // pendant une frappe, qu'on ne réécrit jamais sous les doigts.
    if (_timer == null && widget.query != _controller.text) {
      _controller.text = widget.query;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _send(String text) {
    _timer?.cancel();
    _timer = null;
    widget.onChanged(text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloTextInput(
      controller: _controller,
      label: l10n.feesFilterSearch,
      placeholder: l10n.feesFilterSearchHint,
      capitalization: EteeloTextCapitalization.none,
      textInputAction: TextInputAction.search,
      prefix: const Padding(
        padding: EdgeInsets.symmetric(horizontal: AppDimensions.spacingM),
        child: Icon(Icons.search, color: AppColors.textMuted),
      ),
      onChanged: (text) {
        _timer?.cancel();
        _timer = Timer(AppConstants.feesPaymentsSearchDebounce, () {
          if (mounted) _send(text);
        });
      },
      onSubmitted: _send,
    );
  }
}
