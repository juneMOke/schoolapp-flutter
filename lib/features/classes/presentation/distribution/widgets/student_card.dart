import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/motion/et_hover_lift.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/distribution_labels.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/class_marks.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « NOM POST-NOM Prénom », entier, sur deux lignes au besoin.
class StudentName extends StatelessWidget {
  final BoardStudent student;
  final bool muted;

  const StudentName(this.student, {super.key, this.muted = false});

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.finance.copyWith(
      color: muted ? AppColors.textMuted : AppColors.financeInk,
    );
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: student.family,
            style: style.copyWith(fontWeight: FontWeight.w700),
          ),
          TextSpan(text: ' ${student.given}'),
        ],
      ),
      style: style,
    );
  }
}

/// La carte d'un élève : qui il est, comment il est arrivé là, et ses gestes
/// ([actions]).
class StudentCard extends StatelessWidget {
  final BoardStudent student;

  /// La recherche l'a trouvé.
  final bool found;

  /// Il se glisse : la poignée le dit.
  final bool draggable;
  final bool isNew;
  final List<Widget> actions;

  const StudentCard({
    super.key,
    required this.student,
    this.found = false,
    this.draggable = false,
    this.isNew = false,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final roomy =
          box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >=
          AppBreakpoints.clsRepStudentWideMin;
      return EtHoverLift(
        borderRadius: AppRadius.brMd,
        lift: draggable ? AppDimensions.motionHoverLift : 0,
        builder: (context, hovered) => Container(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.clsRepStudentMinHeight,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: student.isSuspended
                ? AppColors.suspendedSurface
                : AppColors.surfaceRaised,
            borderRadius: AppRadius.brMd,
            border: Border.all(
              color: found
                  ? AppColors.orDoux
                  : hovered
                  ? AppColors.borderStrong
                  : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              if (draggable) ...[
                Icon(
                  Icons.drag_indicator_rounded,
                  size: AppSpacing.lg,
                  color: hovered
                      ? AppColors.textSecondary
                      : AppColors.textMuted,
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
              _avatar(roomy),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: _identity(context)),
              if (roomy) ...[
                const SizedBox(width: AppSpacing.sm),
                GenderMark(student.gender),
              ],
              for (final action in actions) ...[
                const SizedBox(width: AppSpacing.xs),
                action,
              ],
            ],
          ),
        ),
      );
    },
  );

  /// Faute de place, le sexe se pose sur l'avatar : le nom reste entier.
  Widget _avatar(bool roomy) {
    final avatar = PersonAvatar(
      firstName: student.firstName,
      lastName: student.lastName,
      personId: student.id,
      size: AppDimensions.clsRepAvatar,
      studentPhotoOf: student.id,
    );
    if (roomy) return avatar;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        PositionedDirectional(
          end: -AppSpacing.xs,
          bottom: -AppSpacing.xs,
          child: GenderMark(
            student.gender,
            size: AppDimensions.clsRepGenderBadge,
          ),
        ),
      ],
    );
  }

  Widget _identity(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final suspension = student.suspension;
    final (String text, Color ink)? origin = suspension != null
        ? (
            suspension.since == null
                ? l10n.suspensionBadge
                : l10n.clsRepSuspendedSince(
                    MaterialLocalizations.of(
                      context,
                    ).formatShortDate(suspension.since!.toLocal()),
                  ),
            AppColors.gestureNeutral,
          )
        : isNew || student.placement == StudentPlacement.autoPlacement
        ? (l10n.clsRepNewStudent, AppColors.gestureWarn)
        : student.placement == StudentPlacement.manual
        ? (l10n.clsRepByHand, AppColors.textSecondary)
        : null;
    final small = AppTypography.labelSmall;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        StudentName(student, muted: student.isSuspended),
        if (origin != null || student.isPending)
          Text.rich(
            TextSpan(
              children: [
                if (origin != null)
                  TextSpan(
                    text: origin.$1,
                    style: small.copyWith(
                      color: origin.$2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                if (student.isPending)
                  TextSpan(
                    text: '${origin == null ? '' : ' · '}${l10n.clsRepPending}',
                  ),
              ],
            ),
            style: small.copyWith(color: AppColors.textSecondary),
          ),
      ],
    );
  }
}

/// Un geste de la carte : 30 à la souris, 48 au doigt.
class StudentAction extends StatelessWidget {
  final IconData icon;
  final Color ink;
  final String tooltip;

  /// Nomme l'élève au lecteur d'écran.
  final String label;
  final VoidCallback onPressed;

  /// Faux le temps d'un enregistrement : l'appui ne fait rien, mais le bouton
  /// garde le focus.
  final bool enabled;
  final FocusNode? focusNode;

  const StudentAction({
    super.key,
    required this.icon,
    required this.ink,
    required this.tooltip,
    required this.label,
    required this.onPressed,
    this.enabled = true,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    final target = pointerTarget(context, AppDimensions.clsRepIconButton);
    return Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: label,
        onTap: enabled ? onPressed : null,
        excludeSemantics: true,
        child: SizedBox.square(
          dimension: target,
          child: InkResponse(
            focusNode: focusNode,
            onTap: enabled ? onPressed : () {},
            radius: target / 2,
            child: Center(
              child: Container(
                width: AppDimensions.clsRepIconButton,
                height: AppDimensions.clsRepIconButton,
                decoration: const BoxDecoration(
                  color: AppColors.gestureNeutralSoft,
                  borderRadius: AppRadius.brSm,
                ),
                child: Icon(
                  icon,
                  size: AppSpacing.lg,
                  color: enabled ? ink : AppColors.textMuted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
