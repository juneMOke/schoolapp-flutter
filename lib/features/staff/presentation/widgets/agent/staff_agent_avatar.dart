import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/components/status/record_sync_pill.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_contract_tone.dart';

/// Les initiales de l'agent, cerclées de la couleur de son contrat, avec
/// l'état de sa fiche ; un cercle pointillé tant qu'il n'existe pas.
class StaffAgentAvatar extends StatelessWidget {
  final StaffAgentState state;
  final String today;
  final bool compact;

  /// Où en est l'agent ([staffAgentSync]).
  final RecordSyncState sync;

  const StaffAgentAvatar({
    super.key,
    required this.state,
    required this.today,
    required this.compact,
    required this.sync,
  });

  @override
  Widget build(BuildContext context) {
    final size = compact
        ? AppDimensions.staffAgentAvatarCompact
        : AppDimensions.staffAgentAvatar;
    final member = state.member;
    if (member == null) {
      return CustomPaint(
        painter: const DashedRRectPainter(
          color: AppColors.kubaBannerOnFaint,
          borderRadius: AppRadius.brPill,
          dash: 4,
        ),
        child: SizedBox.square(
          dimension: size,
          child: const Icon(
            Icons.person_add_alt_outlined,
            color: AppColors.kubaBannerOn,
          ),
        ),
      );
    }
    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: StaffContractTone.of(state.kindAt(today)).color,
          ),
          child: PersonAvatar(
            firstName: state.draft.firstName,
            lastName: state.draft.lastName,
            personId: member.id,
            size: size,
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              color: AppColors.kubaBannerStart,
              shape: BoxShape.circle,
            ),
            child: RecordSyncDot(state: sync, size: 12),
          ),
        ),
      ],
    );
  }
}
