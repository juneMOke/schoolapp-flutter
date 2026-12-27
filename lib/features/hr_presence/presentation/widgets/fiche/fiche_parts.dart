import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_profile_tone.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_tone.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_profiles.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/profiles/hr_presence_profiles_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_file_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La clé d'une ligne : un tri ou un filtre rejoue l'arrivée de la liste, une
/// relecture ou une frappe dans la recherche ne rejoue rien.
Key ficheRowKey(HrPresenceProfilesState state, HrAttendanceProfileRow row) =>
    ValueKey((
      row.agent.staffMemberId,
      state.sort,
      state.ascending,
      state.profile,
      state.category,
    ));

/// Une ligne de la liste : le liseré du profil, le survol qui remplit l'œil,
/// toute la surface qui ouvre la fenêtre. Pour le lecteur d'écran, le geste
/// est celui de l'œil : il nomme l'agent.
class FicheRowShell extends StatefulWidget {
  final HrAttendanceProfileRow row;
  final VoidCallback onOpen;
  final EdgeInsetsGeometry padding;
  final Widget Function(BuildContext context, Widget eye) builder;

  const FicheRowShell({
    super.key,
    required this.row,
    required this.onOpen,
    required this.builder,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    ),
  });

  @override
  State<FicheRowShell> createState() => _FicheRowShellState();
}

class _FicheRowShellState extends State<FicheRowShell> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final eye = EteeloRowEyeButton(
      tooltip: l10n.hrPresFileOpen(
        HrPresenceFileLabels.fullName(widget.row.agent),
      ),
      onPressed: widget.onOpen,
      hovered: _hovered,
      rowIsTarget: true,
    );
    return InkWell(
      onTap: widget.onOpen,
      onHover: (value) => setState(() => _hovered = value),
      hoverColor: AppColors.rowHoverWarm,
      hoverDuration: AppMotion.medium,
      excludeFromSemantics: true,
      canRequestFocus: false,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: AppDimensions.hrPresFileRowEdge,
            ),
            child: Padding(
              padding: widget.padding,
              child: widget.builder(context, eye),
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: AppDimensions.hrPresFileRowEdge,
            child: ColoredBox(
              color: PresenceProfileTone.of(widget.row.profile).color,
            ),
          ),
        ],
      ),
    );
  }
}

/// « NOM POST-NOM Prénom », et sa fonction dessous.
class FicheAgentName extends StatelessWidget {
  final HrAttendanceProfileRow row;

  /// `null` : pas de seconde ligne.
  final String? detail;

  const FicheAgentName({super.key, required this.row, this.detail});

  @override
  Widget build(BuildContext context) {
    final given = HrPresenceFileLabels.given(row.agent);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(
            text: HrPresenceFileLabels.family(row.agent),
            style: const TextStyle(fontWeight: FontWeight.w700),
            children: [
              if (given.isNotEmpty)
                TextSpan(
                  text: ' $given',
                  style: const TextStyle(
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
          style: AppTypography.finance.copyWith(color: AppColors.financeInk),
        ),
        if (detail case final text? when text.isNotEmpty)
          Text(
            text,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
      ],
    );
  }
}

/// L'avatar cerclé de la couleur du profil.
class FicheAvatar extends StatelessWidget {
  final HrAttendanceProfileRow row;

  const FicheAvatar({super.key, required this.row});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(2),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: PresenceProfileTone.of(row.profile).color,
    ),
    child: PersonAvatar(
      firstName: row.agent.firstName ?? '',
      lastName: row.agent.lastName,
      personId: row.agent.staffMemberId,
      size: AppDimensions.hrPresFileRowRing - 4,
    ),
  );
}

/// Une pastille teintée d'une carte (« 1 retard · 37 min »).
class FicheChip extends StatelessWidget {
  final String label;
  final PresenceStatus status;

  const FicheChip({super.key, required this.label, required this.status});

  @override
  Widget build(BuildContext context) {
    final tone = PresenceTone.of(status);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      decoration: BoxDecoration(
        color: tone.soft,
        borderRadius: AppRadius.brPill,
      ),
      child: Text(
        label,
        style: AppTypography.labelSmall.copyWith(
          color: tone.ink,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
