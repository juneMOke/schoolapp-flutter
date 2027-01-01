import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Afficher [20] par page » (v2.2, R17, img25) : 10 à 50 élèves par page.
/// Changer revient à la page 1 et rejoue la cascade (M11, Q16) — la page
/// s'en charge.
class FePageSizePicker extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const FePageSizePicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final caption = AppTextStyles.caption.copyWith(
      color: AppColors.textSecondary,
    );
    // Une Wrap : au téléphone en texte ×1,3, « par page » passe dessous
    // plutôt que de déborder.
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(l10n.fePageSizeShow, style: caption),
        SizedBox(
          width: AppDimensions.fePageSizeMenu,
          child: EteeloSelectInput<int>(
            label: l10n.fePageSizeLabel,
            hideLabel: true,
            density: EteeloSelectDensity.compact,
            searchable: false,
            minWidth: AppDimensions.fePageSizeMenu,
            value: value,
            items: [
              for (final n in FirstEnrollmentQuery.pageSizes)
                EteeloSelectItem(value: n, label: '$n'),
            ],
            onChanged: (n) {
              if (n != null && n != value) onChanged(n);
            },
          ),
        ),
        Text(l10n.fePageSizePerPage, style: caption),
      ],
    );
  }
}
