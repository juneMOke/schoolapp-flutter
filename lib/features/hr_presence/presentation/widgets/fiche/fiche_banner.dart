import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_tabs.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/profiles/hr_presence_profiles_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_file_labels.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_presence_banner.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_presence_network_pill.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_presence_online.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/hr_attendance_report_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau : la portée, le mois et ses flèches (ou l'année scolaire), le
/// réseau et le PDF de la liste.
class FicheBanner extends StatelessWidget {
  final HrPresenceProfilesState state;
  final double width;

  const FicheBanner({super.key, required this.state, required this.width});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<HrPresenceProfilesCubit>();
    return HrPresenceBanner(
      title: l10n.subMenuHrPresenceFiche,
      intro: l10n.hrPresenceFicheSubtitle,
      width: width,
      actions: [
        _pdf(l10n),
        HrPresenceNetworkPill(pending: state.unsynced),
      ],
      children: [
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            KubaBannerTabs<bool>(
              tabs: [
                KubaBannerTab(value: false, label: l10n.hrPresenceScopeMonthly),
                KubaBannerTab(value: true, label: l10n.hrPresenceScopeYearly),
              ],
              selected: state.yearly,
              onSelected: cubit.setYearly,
              semanticsLabel: l10n.hrPresenceScopeA11y,
            ),
            if (state.yearly) _year(l10n) else _month(context, l10n, cubit),
          ],
        ),
      ],
    );
  }

  static final TextStyle _style = AppTypography.titleSmall.copyWith(
    color: AppColors.kubaBannerOn,
  );

  Widget _year(AppLocalizations l10n) {
    final name = state.data?.schoolYear?.name;
    return Text(
      name == null
          ? l10n.hrPresFileSchoolYearBare
          : l10n.hrPresFileSchoolYear(HrPresenceFileLabels.year(name)),
      style: _style,
    );
  }

  Widget _month(
    BuildContext context,
    AppLocalizations l10n,
    HrPresenceProfilesCubit cubit,
  ) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      FicheNavButton(
        icon: Icons.chevron_left,
        tooltip: l10n.presenceMarkPreviousMonth,
        onPressed: state.canStepBack ? () => cubit.stepMonth(-1) : null,
      ),
      Flexible(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            HrPresenceFileLabels.monthTitle(
              MaterialLocalizations.of(context),
              state.month,
            ),
            style: _style,
          ),
        ),
      ),
      FicheNavButton(
        icon: Icons.chevron_right,
        tooltip: l10n.presenceMarkNextMonth,
        onPressed: state.isCurrentMonth ? null : () => cubit.stepMonth(1),
      ),
    ],
  );

  /// La liste affichée, filtres compris ; composée par le serveur, donc en
  /// ligne seulement.
  Widget _pdf(AppLocalizations l10n) => HrPresenceOnline(
    builder: (context, online) => HrAttendanceReportButton(
      kind: HrAttendanceReportKind.profiles,
      tooltip: online ? null : l10n.hrPresFilePdfOffline,
      onDownload: !online || state.visibleRows.isEmpty
          ? null
          : (report) => report.downloadProfiles(
              state.scope,
              search: state.text,
              category: state.category,
              profile: state.profile,
            ),
    ),
  );
}

/// Une flèche du bandeau : 40 à l'œil, 48 au doigt.
class FicheNavButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const FicheNavButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    tooltip: tooltip,
    icon: Icon(icon, size: AppDimensions.finCollectSwapIcon),
    color: AppColors.kubaBannerOn,
    disabledColor: AppColors.kubaBannerOnFaint,
    style: IconButton.styleFrom(
      fixedSize: const Size.square(AppDimensions.hrPresFileSquareNav),
      minimumSize: const Size.square(AppDimensions.hrPresFileSquareNav),
      padding: EdgeInsets.zero,
      tapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      backgroundColor: AppColors.kubaBannerTile,
      hoverColor: AppColors.kubaBannerTileHover,
      side: const BorderSide(color: AppColors.kubaBannerOnFaint),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.brSm),
    ),
  );
}
