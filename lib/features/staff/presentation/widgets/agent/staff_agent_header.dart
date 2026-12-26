import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_agent_banner.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/components/status/sync_status_cubit.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/file/hr_file_sync_pill.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_dossier_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_agent_sync.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_agent_avatar.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_agent_meta.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau sombre de la page agent : retour, avatar cerclé de la couleur de
/// son contrat, nom, repères ; à droite, où en est la fiche et l'accès à sa
/// modification. À l'étroit, ces derniers passent sous le nom.
class StaffAgentHeader extends StatelessWidget {
  final StaffAgentState state;
  final String today;
  final VoidCallback onBack;

  /// « Modifier le profil » — `null` sans le droit, ou hors consultation.
  final VoidCallback? onEdit;

  const StaffAgentHeader({
    super.key,
    required this.state,
    required this.today,
    required this.onBack,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final compact =
        MediaQuery.sizeOf(context).width <
        MediaQuery.textScalerOf(context).scale(AppBreakpoints.pageHeroRowMin);
    final sync = context.select<StaffDossierCubit, RecordSyncState>(
      (cubit) => staffAgentSync(state, cubit.state),
    );
    final sending =
        context.watch<SyncStatusCubit?>()?.state.status == SyncStatus.syncing;
    final trailing = _trailing(
      AppLocalizations.of(context)!,
      sync,
      sending: sending,
    );
    final meta = state.member == null
        ? null
        : Semantics(
            container: true,
            child: StaffAgentMeta(state: state, today: today),
          );
    return StaffAgentBanner(
      child: compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    ..._leading(sync, compact: true),
                    Expanded(child: _name(context)),
                  ],
                ),
                if (meta != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  meta,
                ],
                if (trailing.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    runSpacing: AppSpacing.sm,
                    children: trailing,
                  ),
                ],
              ],
            )
          : Row(
              children: [
                ..._leading(sync, compact: false),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _name(context),
                      if (meta != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        meta,
                      ],
                    ],
                  ),
                ),
                for (final widget in trailing) ...[
                  const SizedBox(width: AppSpacing.md),
                  widget,
                ],
              ],
            ),
    );
  }

  List<Widget> _leading(RecordSyncState sync, {required bool compact}) => [
    StaffBackTile(onBack: onBack),
    const SizedBox(width: AppSpacing.gridGap),
    StaffAgentAvatar(state: state, today: today, compact: compact, sync: sync),
    const SizedBox(width: AppSpacing.gridGap),
  ];

  Widget _name(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final draft = state.draft;
    final name = [
      draft.lastName,
      draft.middleName,
      draft.firstName,
    ].map((part) => part.trim()).where((part) => part.isNotEmpty).join(' ');
    final eyebrow = switch (state.mode) {
      StaffAgentMode.create => l10n.staffAgentStepEyebrow(
        state.step + 1,
        StaffAgentState.stepCount,
      ),
      StaffAgentMode.edit => l10n.staffAgentEditEyebrow,
      StaffAgentMode.view => state.member?.jobTitle ?? '',
    };
    // Lu d'un seul tenant : où l'on est, puis qui.
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (eyebrow.isNotEmpty)
            Text(
              eyebrow.toUpperCase(),
              style: AppTypography.eyebrow.copyWith(color: AppColors.orDoux),
            ),
          StaffBannerTitle(name.isEmpty ? l10n.staffAgentNew : name),
        ],
      ),
    );
  }

  List<Widget> _trailing(
    AppLocalizations l10n,
    RecordSyncState sync, {
    required bool sending,
  }) => [
    if (state.member != null)
      Semantics(
        container: true,
        child: HrFileSyncPill(state: sync, sending: sending),
      ),
    if (onEdit != null)
      EteeloButton.primary(
        label: l10n.staffActionEdit,
        icon: Icons.edit_outlined,
        onPressed: onEdit,
        size: EteeloButtonSize.regular,
        fullWidth: false,
      ),
  ];
}
