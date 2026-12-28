import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_roster.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Afficher [25] par page ». Celui du personnel a d'autres tailles.
class RosterPageSize extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const RosterPageSize({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final caption = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(l10n.fePageSizeShow, style: caption),
        SizedBox(
          width: AppDimensions.fePageSizeMenu,
          child: EteeloSelectInput<int>(
            label: l10n.clsListPageSize,
            hideLabel: true,
            density: EteeloSelectDensity.compact,
            searchable: false,
            minWidth: AppDimensions.fePageSizeMenu,
            value: value,
            items: [
              for (final size in RosterQuery.pageSizes)
                EteeloSelectItem(value: size, label: '$size'),
            ],
            onChanged: (size) {
              if (size != null && size != value) onChanged(size);
            },
          ),
        ),
        Text(l10n.fePageSizePerPage, style: caption),
      ],
    );
  }
}
