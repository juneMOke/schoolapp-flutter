import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_error_spot.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_diploma.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_job_catalog.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_form_block.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_synced_text_input.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un diplôme en saisie : niveau, intitulé, établissement, année.
class StaffDiplomaFields extends StatelessWidget {
  final StaffDiploma diploma;
  final bool canRemove;

  /// Cette ligne est celle qui manque de quelque chose.
  final bool wrong;
  final ValueChanged<StaffDiploma> onChanged;
  final VoidCallback onRemove;

  const StaffDiplomaFields({
    super.key,
    required this.diploma,
    required this.canRemove,
    required this.onChanged,
    required this.onRemove,
    this.wrong = false,
  });

  static const int _yearDigits = 4;

  StaffDiploma _with({
    String? level,
    String? title,
    String? institution,
    int? Function()? year,
  }) => StaffDiploma(
    level: level ?? diploma.level,
    title: title ?? diploma.title,
    institution: institution ?? diploma.institution,
    graduationYear: year == null ? diploma.graduationYear : year(),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final levels = [
      if (diploma.level.isNotEmpty &&
          !StaffJobCatalog.diplomaLevels.contains(diploma.level))
        diploma.level,
      ...StaffJobCatalog.diplomaLevels,
    ];
    return StaffErrorSpot(
      wrong: wrong,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: StaffFieldGrid(
                columns: 4,
                children: [
                  EteeloSelectInput<String>(
                    label: l10n.staffFieldDiplomaLevel,
                    value: diploma.level.isEmpty ? null : diploma.level,
                    items: [
                      for (final level in levels)
                        EteeloSelectItem(value: level, label: level),
                    ],
                    onChanged: (v) => onChanged(_with(level: v ?? '')),
                  ),
                  StaffSyncedTextInput(
                    value: diploma.title,
                    label: l10n.hrAgentDiplomaTitle,
                    onChanged: (v) => onChanged(_with(title: v)),
                  ),
                  StaffSyncedTextInput(
                    value: diploma.institution ?? '',
                    label: l10n.staffFieldDiplomaInstitution,
                    onChanged: (v) => onChanged(_with(institution: v)),
                  ),
                  StaffSyncedTextInput(
                    value: diploma.graduationYear?.toString() ?? '',
                    label: l10n.staffFieldDiplomaYear,
                    keyboardType: EteeloTextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(_yearDigits),
                    ],
                    onChanged: (v) =>
                        onChanged(_with(year: () => int.tryParse(v.trim()))),
                  ),
                ],
              ),
            ),
            if (canRemove)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xl),
                child: IconButton(
                  tooltip: l10n.staffDiplomaRemove,
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Un diplôme en lecture : le code du niveau en pastille, l'intitulé, puis le
/// reste.
class StaffDiplomaLine extends StatelessWidget {
  final StaffDiploma diploma;
  final bool first;

  const StaffDiplomaLine({
    super.key,
    required this.diploma,
    required this.first,
  });

  @override
  Widget build(BuildContext context) {
    final place = diploma.institution?.trim() ?? '';
    final details = [
      diploma.level,
      if (place.isNotEmpty) place,
      if (diploma.graduationYear case final year?) '$year',
    ].join(' · ');
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      decoration: first
          ? null
          : const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: const BoxDecoration(
              color: AppColors.bleuProfond,
              borderRadius: AppRadius.brSm,
            ),
            child: Text(
              // « G3 — Graduat » : le code seul.
              diploma.level.split(' — ').first,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.textOnDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(diploma.title, style: AppTypography.titleSmall),
                Text(
                  details,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
