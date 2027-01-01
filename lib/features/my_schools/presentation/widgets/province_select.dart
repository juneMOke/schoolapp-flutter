import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La province éducationnelle, dans la liste comme sur le tableau de bord ;
/// `null` = toutes.
class ProvinceSelect extends StatelessWidget {
  final List<String> provinces;
  final String? value;
  final ValueChanged<String?> onChanged;

  const ProvinceSelect({
    super.key,
    required this.provinces,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LabelledField(
      label: l10n.msProvince,
      child: EteeloSelectInput<String>(
        label: l10n.msProvince,
        hideLabel: true,
        minWidth: 0,
        value: value ?? '',
        items: [
          EteeloSelectItem(value: '', label: l10n.msAllProvinces),
          for (final p in provinces) EteeloSelectItem(value: p, label: p),
        ],
        onChanged: (value) => onChanged((value ?? '').isEmpty ? null : value),
      ),
    );
  }
}

/// Un libellé léger au-dessus d'un filtre. Le champ se nomme déjà lui-même pour
/// les lecteurs d'écran.
class LabelledField extends StatelessWidget {
  final String label;
  final Widget child;

  const LabelledField({super.key, required this.label, required this.child});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: AppSpacing.xs,
    children: [
      ExcludeSemantics(
        child: Text(
          label,
          style: AppTextStyles.body.copyWith(
            fontSize: 13,
            letterSpacing: 0,
            color: AppColors.textSecondary,
          ),
        ),
      ),
      child,
    ],
  );
}
