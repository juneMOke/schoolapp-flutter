import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/segmented_tab_filter.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_ceremony_script.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les réglages avant de commencer (P17) : ordre, déroulé, élèves sous le
/// seuil, « Commencer ».
class PalmaresCeremonySettingsView extends StatelessWidget {
  final PalmaresClassBlock block;
  final PalmaresCeremonySettings settings;
  final ValueChanged<PalmaresCeremonySettings> onChanged;
  final VoidCallback onStart;

  const PalmaresCeremonySettingsView({
    super.key,
    required this.block,
    required this.settings,
    required this.onChanged,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.spacingL),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimensions.rplCeremonyMaxWidth,
          ),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.spacingL),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.rplCeremonyProclamation,
                    style: AppTypography.titleLarge.copyWith(
                      color: AppColors.bleuProfond,
                    ),
                  ),
                  Text(
                    palmaresClassTitle(l10n, block),
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spacingL),
                  SegmentedTabFilter<bool>(
                    style: SegmentedTabFilterStyle.window,
                    selected: settings.firstToLast,
                    onSelected: (v) =>
                        onChanged(settings.copyWith(firstToLast: v)),
                    options: [
                      SegmentedTabOption(
                        label: l10n.rplCeremonyFirstToLast,
                        value: true,
                      ),
                      SegmentedTabOption(
                        label: l10n.rplCeremonyLastToFirst,
                        value: false,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spacingM),
                  SegmentedTabFilter<bool>(
                    style: SegmentedTabFilterStyle.window,
                    selected: settings.perStudent,
                    onSelected: (v) =>
                        onChanged(settings.copyWith(perStudent: v)),
                    options: [
                      SegmentedTabOption(
                        label: l10n.rplCeremonyPerStudent,
                        value: true,
                      ),
                      SegmentedTabOption(
                        label: l10n.rplCeremonyPerMention,
                        value: false,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spacingS),
                  CheckboxListTile(
                    value: settings.includeBelow,
                    onChanged: (v) =>
                        onChanged(settings.copyWith(includeBelow: v ?? false)),
                    title: Text(l10n.rplCeremonyIncludeBelow),
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                  const SizedBox(height: AppDimensions.spacingM),
                  FilledButton.icon(
                    onPressed: onStart,
                    icon: const Icon(Icons.play_arrow),
                    label: Text(l10n.rplCeremonyStart),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, AppDimensions.minTouchTarget),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spacingS),
                  Text(
                    l10n.rplCeremonyKeys,
                    textAlign: TextAlign.center,
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
