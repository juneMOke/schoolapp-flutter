import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/presence_profile.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_labels.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_profile_tone.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/fiche/hr_presence_fiche_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_file_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Qui : l'avatar cerclé de la couleur du profil, le nom, la fonction et le
/// badge du profil. Pendant la lecture, le fichier de la tablette suffit à
/// nommer l'agent.
class AgentWindowIdentity extends StatelessWidget {
  final HrPresenceFicheState state;

  const AgentWindowIdentity({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final agent = state.agent;
    if (agent == null) {
      return const SizedBox(height: AppDimensions.hrPresFileAvatar);
    }
    final profile = state.profile;
    final tone = PresenceProfileTone.of(
      profile ?? PresenceProfile.notEvaluated,
    );
    final given = HrPresenceFileLabels.given(agent);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(AppDimensions.hrPresFileAvatarBorder),
          decoration: BoxDecoration(shape: BoxShape.circle, color: tone.color),
          child: PersonAvatar(
            firstName: agent.firstName ?? '',
            lastName: agent.lastName,
            personId: agent.staffMemberId,
            size:
                AppDimensions.hrPresFileAvatar -
                2 * AppDimensions.hrPresFileAvatarBorder,
          ),
        ),
        const SizedBox(width: AppSpacing.gridGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // L'agent suivant ou précédent s'annonce (§9).
              Semantics(
                header: true,
                liveRegion: true,
                child: Text.rich(
                  TextSpan(
                    text: HrPresenceFileLabels.family(agent),
                    children: [
                      if (given.isNotEmpty)
                        TextSpan(
                          text: ' $given',
                          style: const TextStyle(fontWeight: FontWeight.w400),
                        ),
                    ],
                  ),
                  style: AppTypography.serifTitle.copyWith(
                    color: AppColors.kubaBannerOn,
                    fontSize: AppDimensions.hrPresFileName,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    HrPresenceFileLabels.role(l10n, agent),
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.kubaBannerOnMuted,
                    ),
                  ),
                  if (profile != null) HrPresenceProfileBadge(profile: profile),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Le profil d'un agent : son point, son nom ; sa règle à l'infobulle.
class HrPresenceProfileBadge extends StatelessWidget {
  final PresenceProfile profile;

  const HrPresenceProfileBadge({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = PresenceProfileTone.of(profile);
    return Tooltip(
      message: HrPresenceFileLabels.rule(l10n, profile),
      excludeFromSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm + AppSpacing.xs / 2,
          vertical: AppSpacing.xs / 2 + 1,
        ),
        decoration: BoxDecoration(
          color: tone.soft,
          borderRadius: AppRadius.brPill,
          border: Border.all(color: tone.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: AppDimensions.hrDotSize,
              height: AppDimensions.hrDotSize,
              decoration: BoxDecoration(
                color: tone.color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: AppSpacing.tight),
            Flexible(
              child: Text(
                PresenceLabels.profile(l10n, profile),
                style: AppTypography.labelSmall.copyWith(
                  color: tone.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
