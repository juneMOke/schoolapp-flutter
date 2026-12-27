import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_head.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/fiche/hr_presence_fiche_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_identity.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_ring.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_scope.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_square.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_tiles.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La tête : l'identité et le profil, l'anneau de présence, la portée et le
/// mois, puis les quatre chiffres.
class AgentWindowHead extends StatelessWidget {
  final HrPresenceFicheState state;
  final List<String> order;
  final ValueChanged<int> onStep;
  final bool compact;

  const AgentWindowHead({
    super.key,
    required this.state,
    required this.order,
    required this.onStep,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final kpis = state.kpis;
    final ring = AgentWindowRing(
      percent: kpis?.presenceRatePct,
      replayKey: (state.agentId, state.month, state.yearly),
    );
    final identity = AgentWindowIdentity(state: state);
    return KubaHead(
      filet: true,
      padding: EdgeInsets.all(
        compact ? AppSpacing.gridGap : AppDimensions.finCollectHeadSide,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _bar(context),
          const SizedBox(height: AppSpacing.sm),
          if (compact) ...[
            identity,
            const SizedBox(height: AppSpacing.md),
            Align(alignment: Alignment.centerLeft, child: ring),
          ] else
            Row(
              children: [
                Expanded(child: identity),
                const SizedBox(width: AppSpacing.lg),
                ring,
              ],
            ),
          const SizedBox(height: AppSpacing.md),
          AgentWindowScope(state: state),
          if (kpis != null && !state.isHoliday) ...[
            const SizedBox(height: AppSpacing.md),
            AgentWindowTiles(
              kpis: kpis,
              hourly: state.agent?.isHourly ?? false,
            ),
          ],
        ],
      ),
    );
  }

  /// « Fiche de présence », le rang dans la liste, les flèches et la croix.
  Widget _bar(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final index = order.indexOf(state.agentId);
    return Row(
      children: [
        Expanded(
          child: Text(
            l10n.hrPresFileWindowTitle,
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.orDoux,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (index >= 0 && order.length > 1) ...[
          Text(
            l10n.hrPresFilePosition(index + 1, order.length),
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.kubaBannerOnMuted,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          AgentWindowSquare(
            icon: Icons.chevron_left,
            tooltip: l10n.hrPresFilePrevious,
            onPressed: index > 0 ? () => onStep(-1) : null,
          ),
          AgentWindowSquare(
            icon: Icons.chevron_right,
            tooltip: l10n.hrPresFileNext,
            onPressed: index < order.length - 1 ? () => onStep(1) : null,
          ),
        ],
        AgentWindowSquare(
          icon: Icons.close,
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
