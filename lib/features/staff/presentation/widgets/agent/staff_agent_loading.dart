import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/content_max_width.dart';
import 'package:school_app_flutter/core/widgets/kuba_pattern_layer.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member_draft.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_draft_validator.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_rights.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_agent_banner.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_section_tabs.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_stepper.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La page agent pendant sa première lecture (M1) : le bandeau et les sections
/// à leur place, des blocs fantômes dessous. Rien ne s'y touche que le retour.
class StaffAgentLoading extends StatelessWidget {
  final bool creating;
  final VoidCallback onBack;

  const StaffAgentLoading({
    super.key,
    required this.creating,
    required this.onBack,
  });

  static const int _blocks = 4;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = StaffAgentState(
      mode: creating ? StaffAgentMode.create : StaffAgentMode.view,
      rights: StaffAgentRights.all,
      draft: const StaffMemberDraft(id: ''),
      validation: const StaffDraftValidation(),
    );
    void still(int _) {}
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StaffAgentBanner(
            child: Row(
              children: [
                StaffBackTile(onBack: onBack),
                const SizedBox(width: AppSpacing.gridGap),
                Expanded(child: StaffBannerTitle(l10n.hrAgentLoading)),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                const KubaPatternLayer(),
                SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xl,
                  ),
                  child: ContentMaxWidth(
                    maxWidth: AppDimensions.staffAgentBodyMaxWidth,
                    heightFactor: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ExcludeFocus(
                          child: AbsorbPointer(
                            child: ExcludeSemantics(
                              child: creating
                                  ? StaffStepper(state: state, onTap: still)
                                  : StaffSectionTabs(
                                      state: state,
                                      dossier: null,
                                      onTap: still,
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        EteeloListSkeleton(
                          rowCount: _blocks,
                          showAvatar: false,
                          semanticsLabel: l10n.hrAgentLoading,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
