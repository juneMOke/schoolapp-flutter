import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/geo/address_geo_catalog.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/widgets/kuba_pattern_layer.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_agent_body.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_agent_footer.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_agent_header.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_agent_navigation.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_section_backdrop.dart';

/// La mise en page de la fiche : bandeau, sections, contenu, et le pied en
/// barre basse.
class StaffAgentScaffold extends StatelessWidget {
  final StaffAgentState state;
  final String today;
  final AddressGeoCatalog? catalog;

  /// Pour retrouver, sous le contenu, le premier champ à corriger.
  final Key bodyKey;
  final bool hasChanges;
  final VoidCallback onEdit;
  final VoidCallback onLeave;
  final ValueChanged<int> onStep;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onSave;

  const StaffAgentScaffold({
    super.key,
    required this.state,
    required this.today,
    required this.catalog,
    required this.bodyKey,
    required this.hasChanges,
    required this.onEdit,
    required this.onLeave,
    required this.onStep,
    required this.onPrevious,
    required this.onNext,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final visible = MediaQuery.sizeOf(context).height - keyboard;
    final low = visible < AppBreakpoints.bannerCompactMaxHeight;
    // Téléphone couché, clavier ouvert : le pied ne le suit pas, il ne
    // resterait rien au champ.
    final lifts = visible >= AppBreakpoints.bottomBarAboveKeyboardMinVisible;
    final header = StaffAgentHeader(
      state: state,
      today: today,
      onBack: onLeave,
      onEdit: state.isEditable || !state.canEdit || state.saving
          ? null
          : onEdit,
    );
    return Scaffold(
      backgroundColor: AppColors.surface,
      // En barre basse : un message passe au-dessus, jamais sur les boutons.
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(bottom: lifts ? keyboard : 0),
        child: StaffAgentFooter(
          state: state,
          hasChanges: hasChanges,
          onPrevious: onPrevious,
          onNext: onNext,
          onSave: onSave,
          onLeave: onLeave,
        ),
      ),
      body: Column(
        children: [
          // Toujours une place, même vide : la section garde la sienne, et le
          // champ en saisie son focus, quand le clavier s'ouvre.
          if (low) const SizedBox.shrink() else header,
          Expanded(
            child: Stack(
              children: [
                StaffSectionBackdrop(step: state.step),
                const KubaPatternLayer(),
                StaffAgentBody(
                  key: bodyKey,
                  state: state,
                  catalog: catalog,
                  today: today,
                  header: low ? header : null,
                  navigation: StaffAgentNavigation(
                    state: state,
                    today: today,
                    onTap: onStep,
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
