import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_category_key.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_roster_query.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_window.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/common/hr_segments.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/file/hr_file_tiles.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_query.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_view.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau du Fichier : titre et effectif, réseau, « Nouvel agent », tuiles
/// et filtre Contrat. Le vide et l'erreur ne gardent que la tête.
class HrFileBanner extends StatelessWidget {
  /// `null` tant que le fichier n'est pas lu, et en erreur.
  final StaffFileView? view;
  final double width;
  final HrRosterQuery query;

  /// La pastille du réseau ; `null` quand l'écran ne connaît pas le réseau.
  final Widget? network;

  /// Le filtre Contrat : montré pendant la lecture, pas en erreur ni vide.
  final bool showContracts;

  /// `null` : création impossible (base illisible).
  final VoidCallback? onCreate;
  final ValueChanged<HrCategoryKey> onCategory;
  final VoidCallback onIncomplete;
  final ValueChanged<StaffContractFilter?> onContract;

  const HrFileBanner({
    super.key,
    required this.view,
    required this.width,
    required this.query,
    required this.network,
    required this.showContracts,
    required this.onCreate,
    required this.onCategory,
    required this.onIncomplete,
    required this.onContract,
  });

  static const _wide = EdgeInsets.fromLTRB(
    AppDimensions.finFeesBannerInset,
    AppDimensions.finFeesBannerTop,
    AppDimensions.finFeesBannerInset,
    AppDimensions.finFeesBannerInsetV,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final narrow = HrWindow.isNarrow(context);
    final file = view;
    return KubaBanner(
      stripe: false,
      goldFilet: true,
      child: Padding(
        padding: narrow ? EdgeInsets.zero : _wide,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _head(l10n, narrow),
            if (file != null && !file.isFileEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              HrFileTiles(
                view: file,
                width: width,
                query: query,
                onCategory: onCategory,
                onIncomplete: onIncomplete,
              ),
            ],
            if (showContracts) ...[
              const SizedBox(height: AppSpacing.lg),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: _contracts(l10n, file),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Les nombres sont ceux du fichier entier : ils ne suivent pas les autres
  /// filtres. « Contrat à poser » n'apparaît que s'il y en a.
  Widget _contracts(AppLocalizations l10n, StaffFileView? file) {
    int? count(StaffContractFilter filter) => file?.byContract[filter];
    return HrSegments<StaffContractFilter?>(
      onBanner: true,
      semanticsLabel: l10n.hrFileContractFilter,
      selected: query.contract,
      onSelected: onContract,
      options: [
        (
          value: null,
          label: l10n.hrDashAll,
          dot: null,
          count: file?.all.length,
        ),
        for (final (filter, label, dot) in [
          (
            StaffContractFilter.permanent,
            l10n.hrFilePermanents,
            AppColors.finDashTileUsd,
          ),
          (
            StaffContractFilter.vacataire,
            l10n.hrFileVacataires,
            AppColors.finDashTrendDownInk,
          ),
          (
            StaffContractFilter.conventionne,
            l10n.hrFileConventionnes,
            AppColors.finDashTileCdf,
          ),
          (
            StaffContractFilter.none,
            l10n.hrFileNoContract,
            AppColors.kubaBannerOnMuted,
          ),
        ])
          if (filter != StaffContractFilter.none ||
              (count(filter) ?? 0) > 0 ||
              query.contract == filter)
            (value: filter, label: label, dot: dot, count: count(filter)),
      ],
    );
  }

  Widget _head(AppLocalizations l10n, bool narrow) {
    final file = view;
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KubaBannerOvertitle(l10n.hrPersonnelEyebrow),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.subMenuHrPersonnelFile,
          style: AppTypography.serifTitle.copyWith(
            color: AppColors.kubaBannerOn,
            fontSize: narrow
                ? AppTypography.headlineMedium.fontSize
                : AppTypography.headlineLarge.fontSize,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          file == null
              ? l10n.hrFileIntroUnknown
              : l10n.hrFileIntro(l10n.hrAgentsCount(file.all.length)),
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.kubaBannerOnMuted,
          ),
        ),
      ],
    );
    final actions = Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ?network,
        PermissionGate.access(
          kStaffWriteAccess,
          // Ctrl+N : la même fiche neuve que le bouton, sous le même droit.
          child: PageActionShortcut(
            action: PageAction.create,
            onInvoke: onCreate,
            child: KubaButton(
              label: l10n.staffActionNewAgent,
              icon: Icons.person_add_alt,
              height: AppDimensions.minTouchTarget,
              onPressed: onCreate,
            ),
          ),
        ),
      ],
    );
    // Le réseau et « Nouvel agent » ne tiennent à côté du texte que sur une
    // page large : une tablette en portrait les a dessous, en taille normale.
    if (width < AppBreakpoints.detailCompactMax) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          texts,
          const SizedBox(height: AppSpacing.md),
          actions,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: texts),
        const SizedBox(width: AppSpacing.lg),
        actions,
      ],
    );
  }
}
