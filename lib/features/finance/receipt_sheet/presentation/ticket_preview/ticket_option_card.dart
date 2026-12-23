import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une carte de réglage cliquable : son bord, son fond et son halo suivent
/// l'état en 180 ms, le fond se teinte au survol.
class _OptionCard extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final Color fill;
  final Color border;
  final bool halo;

  const _OptionCard({
    required this.child,
    required this.onTap,
    required this.fill,
    required this.border,
    this.halo = false,
  });

  @override
  State<_OptionCard> createState() => _OptionCardState();
}

class _OptionCardState extends State<_OptionCard> {
  bool _hot = false;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: etDuration(context, AppMotion.medium),
    curve: AppMotion.outCurve,
    constraints: const BoxConstraints(minHeight: AppDimensions.minTouchTarget),
    decoration: BoxDecoration(
      color: _hot && !widget.halo ? AppColors.finReceiptHover : widget.fill,
      borderRadius: AppRadius.brMd,
      border: Border.all(color: _hot ? AppColors.bleuArdoise : widget.border),
      boxShadow: [
        BoxShadow(
          color: widget.halo
              ? AppColors.finReceiptChosenHalo
              : AppColors.motionShineClear,
          spreadRadius: AppDimensions.finReceiptHaloSpread,
        ),
      ],
    ),
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: widget.onTap,
        onHover: (v) => setState(() => _hot = v),
        onFocusChange: (v) => setState(() => _hot = v),
        borderRadius: AppRadius.brMd,
        hoverColor: AppColors.motionShineClear,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.finReceiptGap,
            vertical: AppSpacing.sm,
          ),
          child: widget.child,
        ),
      ),
    ),
  );
}

class _Texts extends StatelessWidget {
  final String title;
  final String hint;

  const _Texts({required this.title, required this.hint});

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: AppTypography.bodySmall.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.financeInk,
        ),
      ),
      Text(
        hint,
        style: AppTypography.labelSmall.copyWith(
          fontWeight: FontWeight.w400,
          color: AppColors.textSecondary,
        ),
      ),
    ],
  );
}

/// « Ticket 80 mm / imprimante de caisse » : un des deux papiers.
class TicketFormatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  const TicketFormatCard({
    super.key,
    required this.icon,
    required this.title,
    required this.hint,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    inMutuallyExclusiveGroup: true,
    selected: selected,
    button: true,
    child: _OptionCard(
      onTap: onTap,
      halo: selected,
      fill: selected ? AppColors.finReceiptChosen : AppColors.surfaceRaised,
      border: selected ? AppColors.bleuArdoise : AppColors.finReceiptBorder,
      child: Row(
        children: [
          AnimatedContainer(
            duration: etDuration(context, AppMotion.medium),
            width: AppDimensions.finReceiptFormatIcon,
            height: AppDimensions.finReceiptFormatIcon,
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.bleuArdoise
                  : AppColors.finReceiptIconWash,
              borderRadius: AppRadius.brSm,
            ),
            child: Icon(
              icon,
              size: AppDimensions.finReceiptButtonIcon,
              color: selected ? AppColors.blancCasse : AppColors.finReceiptIcon,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _Texts(title: title, hint: hint),
          ),
        ],
      ),
    ),
  );
}

/// « Reste à payer » : un bloc du ticket, imprimé ou non.
class TicketSwitchCard extends StatelessWidget {
  final String title;
  final String hint;
  final bool value;
  final ValueChanged<bool> onChanged;

  const TicketSwitchCard({
    super.key,
    required this.title,
    required this.hint,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    toggled: value,
    child: _OptionCard(
      onTap: () => onChanged(!value),
      fill: value ? AppColors.finReceiptOptionOn : AppColors.surfaceRaised,
      border: value
          ? AppColors.finReceiptOptionOnBorder
          : AppColors.finReceiptBorder,
      child: Row(
        children: [
          Expanded(
            child: _Texts(title: title, hint: hint),
          ),
          const SizedBox(width: AppSpacing.sm),
          AnimatedContainer(
            duration: etDuration(context, AppMotion.medium),
            curve: AppMotion.outCurve,
            width: AppDimensions.finReceiptSwitchWidth,
            height: AppDimensions.finReceiptSwitchHeight,
            padding: const EdgeInsets.all(AppDimensions.finReceiptSwitchPad),
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            decoration: BoxDecoration(
              color: value
                  ? AppColors.finReceiptSwitchOn
                  : AppColors.finReceiptSwitchOff,
              borderRadius: AppRadius.brPill,
            ),
            child: const AspectRatio(
              aspectRatio: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surfaceRaised,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
