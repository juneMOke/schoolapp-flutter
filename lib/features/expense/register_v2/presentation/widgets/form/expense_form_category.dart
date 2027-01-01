import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_type_visuals.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Famille, puis rubrique (DEP-09). Un référentiel qui n'a pas encore reçu
/// ses familles ne montre que la rubrique.
class ExpenseFormCategory extends StatelessWidget {
  final List<ExpenseType> types;
  final String typeId;
  final ValueChanged<String> onType;

  const ExpenseFormCategory({
    super.key,
    required this.types,
    required this.typeId,
    required this.onType,
  });

  /// Un type sans famille se range en « Activités », comme au serveur.
  static String _familyOf(ExpenseType type) =>
      type.family?.code ?? ExpenseFamily.activities;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final families = {
      for (final type in types)
        if (type.family != null) type.family!.code: type.family!,
    }.values.toList()..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final current = types.where((t) => t.id == typeId).firstOrNull;
    final family = current == null ? null : _familyOf(current);
    final offered = families.isEmpty
        ? types
        : types.where((t) => _familyOf(t) == family);
    final fields = [
      if (families.isNotEmpty)
        EteeloSelectInput<String>(
          label: l10n.depFormFamily,
          required: true,
          value: families.any((f) => f.code == family) ? family : null,
          items: [
            for (final f in families)
              EteeloSelectItem(
                value: f.code,
                label: f.accounts == null
                    ? f.label
                    : l10n.expenseJoin(f.accounts!, f.label),
              ),
          ],
          // Changer de famille prend sa première rubrique : le formulaire
          // n'est jamais entre deux.
          onChanged: (code) {
            if (code == null || code == family) return;
            onType(types.firstWhere((t) => _familyOf(t) == code).id);
          },
        ),
      EteeloSelectInput<String>(
        label: l10n.depFormCategory,
        required: true,
        value: current?.id,
        items: [
          for (final type in offered)
            EteeloSelectItem(
              value: type.id,
              label: type.label,
              icon: ExpenseTypeVisuals.icon(type.icon),
            ),
        ],
        onChanged: (id) {
          if (id != null) onType(id);
        },
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) =>
          constraints.maxWidth <
              MediaQuery.textScalerOf(
                context,
              ).scale(AppDimensions.depPaySourceStack)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: fields,
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.md,
              children: [for (final field in fields) Expanded(child: field)],
            ),
    );
  }
}
