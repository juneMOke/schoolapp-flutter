import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/fiche/hr_presence_fiche_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_body.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_foot.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_head.dart';

/// La carte de la fenêtre : tête kuba, corps gris, pied blanc. Au téléphone,
/// une feuille posée en bas ; quand la hauteur manque, la tête défile avec le
/// corps.
class AgentWindowFrame extends StatelessWidget {
  final HrPresenceFicheState state;
  final List<String> order;

  /// Le sens du dernier changement d'agent.
  final bool forward;
  final ValueChanged<int> onStep;
  final ValueChanged<String> onJustify;

  const AgentWindowFrame({
    super.key,
    required this.state,
    required this.order,
    required this.forward,
    required this.onStep,
    required this.onJustify,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final sheet = size.width < AppBreakpoints.detailCompactMax;
    const radius = Radius.circular(AppDimensions.rtbPanelRadius);
    final shape = sheet
        ? const BorderRadius.vertical(top: radius)
        : const BorderRadius.all(radius);
    return SafeArea(
      bottom: false,
      child: Align(
        alignment: sheet ? Alignment.bottomCenter : Alignment.center,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: sheet
                ? double.infinity
                : AppDimensions.hrPresFileWindowWidth,
            maxHeight: size.height * AppDimensions.finCollectPopinMaxPart,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: shape,
              boxShadow: AppElevation.shadowPop,
            ),
            child: Material(
              color: AppColors.surfaceRaised,
              borderRadius: shape,
              clipBehavior: Clip.antiAlias,
              child: _layout(context, sheet),
            ),
          ),
        ),
      ),
    );
  }

  Widget _layout(BuildContext context, bool sheet) => LayoutBuilder(
    builder: (context, box) {
      final room = box.maxHeight / MediaQuery.textScalerOf(context).scale(1);
      final head = AgentWindowHead(
        state: state,
        order: order,
        onStep: onStep,
        compact: sheet,
      );
      final body = ColoredBox(
        color: AppColors.finCollectPopinBody,
        child: Padding(
          padding: EdgeInsets.all(sheet ? AppSpacing.md : AppSpacing.lg),
          child: EtStepSwitcher(
            stepKey: (state.agentId, state.yearly, state.month),
            forward: forward,
            child: AgentWindowBody(state: state, onJustify: onJustify),
          ),
        ),
      );
      final foot = AgentWindowFoot(state: state, compact: sheet);
      const line = Divider(height: 1, color: AppColors.border);
      if (room < AppDimensions.finCollectPopinPinnedMin) {
        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [head, body, line, foot],
          ),
        );
      }
      final pinned = !sheet && room >= AppDimensions.hrPresFileWindowPinnedMin;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (pinned) head,
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [if (!pinned) head, body],
              ),
            ),
          ),
          line,
          foot,
        ],
      );
    },
  );
}
