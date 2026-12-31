import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_action.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart'
    as page_colors;
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/content_max_width.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_config_texts.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_window.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_draft.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La barre basse d'une saisie en cours : combien, quoi, « Annuler »,
/// « Enregistrer ». Absente sans modification.
class PayrollConfigSaveBar extends StatelessWidget {
  final PayrollConfigDraft draft;
  final bool saving;
  final VoidCallback onSave;

  const PayrollConfigSaveBar({
    super.key,
    required this.draft,
    required this.saving,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) => AnimatedSize(
    duration: resultsMotion(context) ? AppMotion.standard : Duration.zero,
    curve: AppMotion.outCurve,
    alignment: Alignment.topCenter,
    child: draft.isDirty
        // Le corps s'arrête au-dessus : la barre garde le fond de la page.
        ? ColoredBox(
            color: page_colors.AppColors.pageBackgroundGradientEnd,
            child: SafeArea(top: false, child: _bar(context)),
          )
        : const SizedBox(width: double.infinity),
  );

  Widget _bar(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final narrow = PayrollWindow.isNarrow(context);
    final text = _text(l10n, narrow);
    final actions = [
      KubaBannerAction(
        label: l10n.payrollCfgCancel,
        corners: AppRadius.brMd,
        onPressed: saving ? null : draft.discard,
      ),
      KubaBannerAction(
        label: l10n.payrollCfgSaveShort,
        icon: Icons.check_rounded,
        corners: AppRadius.brMd,
        fill: AppColors.orDoux,
        ink: AppColors.financeInk,
        onPressed: saving || draft.hasErrors ? null : onSave,
      ),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: ContentMaxWidth(
        maxWidth: PageContentWidth.wide.maxWidthIn(context),
        heightFactor: 1,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: const BoxDecoration(
            color: AppColors.kubaBannerStart,
            borderRadius: AppRadius.brLg,
          ),
          child: narrow
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.sm,
                  children: [
                    text,
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: actions,
                    ),
                  ],
                )
              : Row(
                  spacing: AppSpacing.md,
                  children: [
                    Expanded(child: text),
                    ...actions,
                  ],
                ),
        ),
      ),
    );
  }

  Widget _text(AppLocalizations l10n, bool narrow) {
    final names = {
      for (final field in draft.touched) PayrollConfigTexts.field(l10n, field),
    }.join(', ');
    return Semantics(
      liveRegion: true,
      child: Text(
        draft.hasErrors
            ? l10n.payrollCfgFixErrors
            : [
                l10n.payrollCfgStateDirty(draft.touched.length),
                if (!narrow) names,
              ].join(' · '),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.labelLarge.copyWith(
          color: AppColors.kubaBannerOn,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
