import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/settings/payroll_settings_version.dart';
import 'package:school_app_flutter/features/payroll/domain/services/settings/payroll_settings_diff.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/config/payroll_config_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_config_texts.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_inputs.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_section_card.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_version_popin.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Historique du barème : une ligne par enregistrement, lu en ligne. Son
/// absence ne bloque jamais les réglages.
class PayrollConfigHistory extends StatefulWidget {
  final PayrollConfigForm form;

  const PayrollConfigHistory({super.key, required this.form});

  @override
  State<PayrollConfigHistory> createState() => _PayrollConfigHistoryState();
}

class _PayrollConfigHistoryState extends State<PayrollConfigHistory> {
  static const _first = 6;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PayrollConfigSectionCard(
      section: PayrollSettingsSection.history,
      form: widget.form,
      children: [
        BlocBuilder<PayrollConfigCubit, PayrollConfigState>(
          buildWhen: (previous, current) =>
              previous.history != current.history ||
              previous.versions != current.versions ||
              previous.historyFailure != current.historyFailure,
          builder: (context, state) => switch (state.history) {
            PayrollHistoryLoad.loading => const EteeloListSkeleton(rowCount: 3),
            PayrollHistoryLoad.failure => _failure(
              context,
              l10n,
              state.historyFailure,
            ),
            PayrollHistoryLoad.ready when state.versions.isEmpty =>
              PayrollConfigHint(l10n.payrollCfgHistoryEmpty),
            PayrollHistoryLoad.ready => _versions(l10n, state.versions),
          },
        ),
      ],
    );
  }

  Widget _failure(
    BuildContext context,
    AppLocalizations l10n,
    Failure? failure,
  ) {
    final refused = failure is UnauthorizedFailure;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        PayrollConfigHint(switch (failure) {
          NetworkFailure() => l10n.payrollCfgHistoryOffline,
          UnauthorizedFailure() => l10n.payrollCfgHistoryForbidden,
          _ => l10n.payrollCfgHistoryError,
        }),
        if (!refused)
          EteeloButton.secondary(
            label: l10n.payrollCfgRetry,
            fullWidth: false,
            onPressed: () =>
                unawaited(context.read<PayrollConfigCubit>().loadHistory()),
          ),
      ],
    );
  }

  Widget _versions(
    AppLocalizations l10n,
    List<PayrollSettingsVersion> versions,
  ) {
    final shown = _all ? versions : versions.take(_first).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: AppRadius.brLg,
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              for (final (index, version) in shown.indexed) ...[
                if (index > 0)
                  const Divider(height: 1, color: AppColors.border),
                _VersionRow(
                  version: version,
                  initial: identical(version, versions.last),
                ),
              ],
            ],
          ),
        ),
        if (shown.length < versions.length)
          TextButton(
            onPressed: () => setState(() => _all = true),
            style: TextButton.styleFrom(
              minimumSize: const Size(0, AppDimensions.minTouchTarget),
            ),
            child: Text(l10n.payrollCfgHistoryMore),
          ),
      ],
    );
  }
}

class _VersionRow extends StatelessWidget {
  final PayrollSettingsVersion version;

  /// La première version : la mise en service.
  final bool initial;

  const _VersionRow({required this.version, required this.initial});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final date = PayrollConfigTexts.moment(context, version.at);
    return InkWell(
      onTap: () => unawaited(PayrollVersionPopin.show(context, version)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          spacing: AppSpacing.md,
          children: [
            Container(
              width: AppDimensions.payrollCfgIcon,
              height: AppDimensions.payrollCfgIcon,
              decoration: BoxDecoration(
                color: version.current
                    ? AppColors.gestureOkSoft
                    : AppColors.surfaceAlt,
                borderRadius: AppRadius.brMd,
              ),
              child: Icon(
                version.current
                    ? Icons.check_circle_outline_rounded
                    : Icons.schedule_rounded,
                size: AppSpacing.lg,
                color: version.current
                    ? AppColors.gestureOk
                    : AppColors.textSecondary,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AppSpacing.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        date,
                        style: AppTypography.labelLarge.copyWith(
                          color: AppColors.financeInk,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (version.current) _current(l10n),
                    ],
                  ),
                  PayrollConfigHint(
                    [
                      ?version.authorName,
                      if (initial) l10n.payrollCfgHistoryInitial,
                      l10n.payrollCfgHistoryChanges(version.changes.length),
                      if (version.changes.isNotEmpty && !initial)
                        PayrollConfigTexts.fields(l10n, version.changes),
                    ].join(' · '),
                  ),
                ],
              ),
            ),
            EteeloRowEyeButton(
              tooltip: l10n.payrollCfgHistoryOpen(date),
              onPressed: () =>
                  unawaited(PayrollVersionPopin.show(context, version)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _current(AppLocalizations l10n) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
    decoration: const BoxDecoration(
      color: AppColors.gestureOkSoft,
      borderRadius: AppRadius.brPill,
    ),
    child: Text(
      l10n.payrollCfgHistoryCurrent,
      style: AppTypography.labelSmall.copyWith(
        color: AppColors.gestureOk,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
