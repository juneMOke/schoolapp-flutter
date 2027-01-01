import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_action.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_pill.dart';
import 'package:school_app_flutter/core/components/grid/equal_height_row.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/on_dark_ink_well.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_presence_banner.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_working_days.dart';
import 'package:school_app_flutter/features/payroll/domain/services/settings/payroll_settings_diff.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_config_texts.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_field.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_inputs.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_dash_cells.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau : l'état du barème, « Enregistrer », et cinq tuiles qui mènent
/// chacune à sa rubrique. Elles suivent la saisie, sans ses valeurs refusées.
class PayrollConfigBanner extends StatelessWidget {
  final PayrollConfigForm form;
  final String month;
  final double width;

  /// L'instant du dernier enregistrement ; `null` : pas encore lu.
  final String? changedAt;
  final bool saving;
  final VoidCallback onSave;
  final ValueChanged<PayrollSettingsSection> onGo;

  const PayrollConfigBanner({
    super.key,
    required this.form,
    required this.month,
    required this.width,
    required this.changedAt,
    required this.saving,
    required this.onSave,
    required this.onGo,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final draft = form.draft;
    return HrPresenceBanner(
      eyebrow: l10n.payrollTbEyebrow,
      title: l10n.payrollCfgTitle,
      intro: l10n.payrollCfgIntro,
      width: width,
      ledger: true,
      children: [
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(liveRegion: true, child: _state(context, l10n)),
            if (!form.readOnly)
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  if (draft.isDirty)
                    KubaBannerAction(
                      label: l10n.payrollCfgDiscard,
                      onPressed: saving ? null : draft.discard,
                    ),
                  KubaBannerAction(
                    label: l10n.payrollCfgSave,
                    icon: Icons.check_rounded,
                    fill: AppColors.bleuArdoise,
                    onPressed: saving || !draft.isDirty || draft.hasErrors
                        ? null
                        : onSave,
                  ),
                ],
              ),
          ],
        ),
        _tiles(context, l10n),
      ],
    );
  }

  Widget _state(BuildContext context, AppLocalizations l10n) {
    if (form.readOnly) {
      return KubaBannerPill(
        text: l10n.payrollCfgStateReadOnly,
        icon: Icons.lock_outline_rounded,
      );
    }
    if (form.draft.isDirty) {
      return PayrollDashPill(
        label: l10n.payrollCfgStateDirty(form.draft.touched.length),
        icon: Icons.edit_outlined,
        ink: AppColors.presenceMarkLateInk,
        soft: AppColors.gestureWarnSoft,
      );
    }
    final at = DateTime.tryParse(changedAt ?? '');
    return PayrollDashPill(
      label: at == null
          ? l10n.payrollCfgStateUpToDate
          : l10n.payrollCfgStateUpToDateOn(PayrollConfigTexts.day(context, at)),
      icon: Icons.check_circle_outline_rounded,
      ink: AppColors.gestureOk,
      soft: AppColors.gestureOkSoft,
    );
  }

  Widget _tiles(BuildContext context, AppLocalizations l10n) {
    final s = form.draft.effective;
    final currency = s.firstCurrency;
    final rule = s.of(currency);
    final others = [
      for (final code in form.draft.currencies)
        if (code != currency && s.of(code).iprFlatInCents > 0)
          PayrollLabels.money(s.of(code).iprFlatInCents, code),
    ];
    final tiles = [
      _Tile(
        section: PayrollSettingsSection.attendance,
        label: l10n.payrollCfgTileDays,
        value: l10n.payrollCfgDaysValue(PayrollWorkingDays.of(month)),
        hint: l10n.payrollCfgTileDaysHint(PayrollLabels.month(context, month)),
        onGo: onGo,
      ),
      _Tile(
        section: PayrollSettingsSection.ipr,
        label: l10n.payrollCfgTileIpr,
        value: s.legalDeductionsEnabled
            ? PayrollLabels.money(rule.iprFlatInCents, currency)
            : l10n.payrollCfgTileIprOff,
        hint: [l10n.payrollCfgTileIprHint, ...others].join(' · '),
        onGo: onGo,
      ),
      if (form.draft.showsWide)
        _Tile(
          section: PayrollSettingsSection.cnss,
          label: l10n.payrollCfgTileEmployer,
          value:
              '${PayrollConfigNumber.decimal(s.employerChargesPermille, 10)} %',
          hint: l10n.payrollCfgTileEmployerHint(
            PayrollConfigNumber.decimal(rule.cnssPermille, 10),
          ),
          onGo: onGo,
        ),
      if (form.draft.showsPayments) ...[
        _Tile(
          section: PayrollSettingsSection.payments,
          label: l10n.payrollCfgTilePayments,
          value: '${s.payments.defaultSharePercent} %',
          hint: s.payments.declarationEnabled
              ? l10n.payrollCfgTilePaymentsBoth
              : l10n.payrollCfgTilePaymentsApproval,
          onGo: onGo,
        ),
        _Tile(
          section: PayrollSettingsSection.arrears,
          label: l10n.payrollCfgTileArrears,
          value: s.payments.arrearsOrder == PayrollArrearsOrder.priorityFirst
              ? l10n.payrollCfgTilePriority
              : l10n.payrollCfgTileOldest,
          hint: l10n.payrollCfgTileArrearsHint(
            s.payments.manualArrearMaxMonths,
          ),
          onGo: onGo,
        ),
      ],
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final fit = (box.maxWidth / AppDimensions.payrollCfgTileMin)
            .floor()
            .clamp(1, tiles.length);
        // Trois tuiles puis deux : jamais une rangée d'une seule après quatre.
        final row = fit >= tiles.length ? tiles.length : fit.clamp(1, 3);
        return Column(
          spacing: AppSpacing.sm,
          children: [
            for (var i = 0; i < tiles.length; i += row)
              EqualHeightRow(
                flexes: List.filled(row, 1),
                gap: AppSpacing.sm,
                children: [
                  for (var j = i; j < i + row; j++)
                    j < tiles.length ? tiles[j] : const SizedBox.shrink(),
                ],
              ),
          ],
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  final PayrollSettingsSection section;
  final String label;
  final String value;
  final String hint;
  final ValueChanged<PayrollSettingsSection> onGo;

  const _Tile({
    required this.section,
    required this.label,
    required this.value,
    required this.hint,
    required this.onGo,
  });

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      child: OnDarkInkWell(
        borderRadius: AppRadius.brLg,
        onTap: () => onGo(section),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.kubaBannerTile,
            borderRadius: AppRadius.brLg,
            border: Border.all(color: AppColors.calendarBannerTileBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs / 2,
            children: [
              Row(
                spacing: AppSpacing.xs,
                children: [
                  Icon(
                    PayrollConfigTexts.section(
                      AppLocalizations.of(context)!,
                      section,
                    ).icon,
                    size: AppSpacing.lg,
                    color: AppColors.orDoux,
                  ),
                  Expanded(
                    child: Text(
                      label.toUpperCase(),
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.kubaBannerOnMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: AppSpacing.md,
                    color: AppColors.kubaBannerOnMuted,
                  ),
                ],
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: AppTypography.titleLarge.copyWith(
                    color: AppColors.kubaBannerOn,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                hint,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.kubaBannerOnMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
