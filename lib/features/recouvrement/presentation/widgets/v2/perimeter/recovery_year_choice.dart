import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_history.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'année relue par le tableau de bord (v3, § 4) : l'année en cours, ou une
/// année passée connue de l'appareil.
class RecoveryYearChoice extends StatelessWidget {
  final String currentName;
  final List<RecoveryPastYear> pastYears;

  /// `null` : l'année en cours.
  final String? selectedId;
  final bool enabled;
  final ValueChanged<String?> onChanged;

  const RecoveryYearChoice({
    super.key,
    required this.currentName,
    required this.pastYears,
    required this.selectedId,
    required this.onChanged,
    this.enabled = true,
  });

  static const _current = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloSelectInput<String>(
      label: l10n.recoveryYearLabel,
      hideLabel: true,
      density: EteeloSelectDensity.compact,
      minWidth: AppDimensions.recoveryYearSelectMinWidth,
      enabled: enabled,
      value: selectedId ?? _current,
      items: [
        EteeloSelectItem(
          value: _current,
          label: l10n.recoveryYearCurrent(currentName),
        ),
        for (final y in pastYears) EteeloSelectItem(value: y.id, label: y.name),
      ],
      onChanged: (value) {
        if (value == null || value == (selectedId ?? _current)) return;
        onChanged(value == _current ? null : value);
      },
    );
  }
}

/// Ce que la version limitée d'une année passée ne montre pas (v3, § 4).
class RecoveryPastYearNote extends StatelessWidget {
  final String yearName;

  const RecoveryPastYearNote({super.key, required this.yearName});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(top: AppDimensions.spacingS),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimensions.spacingS,
        children: [
          const Icon(
            Icons.history,
            size: AppDimensions.recouvrementChevronSize,
            color: AppColors.textSecondary,
          ),
          Expanded(
            child: Text(
              l10n.recoveryPastYearNote(yearName),
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
