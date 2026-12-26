import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/eteelo_activatable.dart';
import 'package:school_app_flutter/core/components/status/record_sync_pill.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/kuba_pattern_layer.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_agent_avatar.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_agent_meta.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/documents/staff_document_row.dart';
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
    final trailing = _trailing(AppLocalizations.of(context)!);
    final meta = state.member == null
        ? null
        : Semantics(
            container: true,
            child: StaffAgentMeta(state: state, today: today),
          );
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.kubaBannerStart,
            AppColors.kubaBannerMid,
            AppColors.kubaBannerEnd,
          ],
        ),
      ),
      child: Stack(
        children: [
          const KubaPatternLayer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.md,
                  ),
                  child: compact
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                ..._leading(context, compact: true),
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
                            ..._leading(context, compact: false),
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
                ),
              ),
              const _Stripe(),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _leading(BuildContext context, {required bool compact}) => [
    _BackTile(onBack: onBack),
    const SizedBox(width: AppSpacing.gridGap),
    StaffAgentAvatar(state: state, today: today, compact: compact),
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
          Semantics(
            header: true,
            child: Text(
              name.isEmpty ? l10n.staffAgentNew : name,
              style: AppTypography.titleLarge.copyWith(
                color: AppColors.kubaBannerOn,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _trailing(AppLocalizations l10n) => [
    if (state.member case final member?)
      Semantics(
        container: true,
        child: StaffPill(child: RecordSyncPill(state: member.syncState)),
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

class _BackTile extends StatelessWidget {
  final VoidCallback onBack;

  const _BackTile({required this.onBack});

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context)!.staffActionBack;
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: EteeloActivatable(
        semanticLabel: label,
        onActivate: onBack,
        builder: (context, highlight) => Container(
          width: AppDimensions.minTouchTarget,
          height: AppDimensions.minTouchTarget,
          decoration: BoxDecoration(
            color: highlight.hovered || highlight.focused
                ? AppColors.kubaBannerTileHover
                : AppColors.kubaBannerTile,
            borderRadius: AppRadius.brMd,
            border: highlight.focused
                ? Border.all(color: AppColors.orDoux, width: 2)
                : null,
          ),
          child: const Icon(Icons.arrow_back, color: AppColors.kubaBannerOn),
        ),
      ),
    );
  }
}

/// Le filet terre cuite → or → vert sous le bandeau.
class _Stripe extends StatelessWidget {
  const _Stripe();

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 3,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.kubaBannerStripeStart,
            AppColors.kubaBannerStripeMid,
            AppColors.kubaBannerStripeEnd,
          ],
        ),
      ),
    ),
  );
}
