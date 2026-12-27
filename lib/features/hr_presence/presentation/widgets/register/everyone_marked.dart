import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Tout le monde est pointé » : la coche éclot avec une lueur, et la
/// validation du rapport s'offre.
class EveryoneMarked extends StatefulWidget {
  /// `null` : rien à valider (jour figé, ou agents hors du filtre).
  final VoidCallback? onValidate;

  const EveryoneMarked({super.key, required this.onValidate});

  @override
  State<EveryoneMarked> createState() => _EveryoneMarkedState();
}

class _EveryoneMarkedState extends State<EveryoneMarked>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: AppMotion.hrPresRegBloom + AppMotion.highlight,
  );
  late final double _part =
      AppMotion.hrPresRegBloom.inMilliseconds / _run.duration!.inMilliseconds;
  late final Animation<double> _bloom = CurvedAnimation(
    parent: _run,
    curve: Interval(0, _part, curve: AppMotion.overshoot),
  );
  late final Animation<double> _glow = CurvedAnimation(
    parent: _run,
    curve: Interval(_part, 1, curve: AppMotion.easeOut),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    etReduceMotion(context) ? _run.value = 1 : _run.forward();
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _run,
    child: _texts(context),
    builder: (context, texts) => Opacity(
      opacity: _bloom.value.clamp(0.0, 1.0),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          children: [
            Transform.scale(
              scale:
                  AppDimensions.hrPresRegBloomFrom +
                  (1 - AppDimensions.hrPresRegBloomFrom) * _bloom.value,
              child: _medallion(),
            ),
            const SizedBox(height: AppSpacing.md),
            texts!,
          ],
        ),
      ),
    ),
  );

  Widget _medallion() => Container(
    width: AppDimensions.hrPresRegDoneMedallion,
    height: AppDimensions.hrPresRegDoneMedallion,
    decoration: BoxDecoration(
      color: AppColors.presenceMarkPresent,
      shape: BoxShape.circle,
      boxShadow: _glow.value == 0 || _glow.value == 1
          ? null
          : [
              BoxShadow(
                color: AppColors.presenceMarkPresent.withValues(
                  alpha: AppDimensions.motionHaloOpacity * (1 - _glow.value),
                ),
                spreadRadius: AppDimensions.hrPresRegBloomGlow * _glow.value,
              ),
            ],
    ),
    child: const Icon(Icons.check, color: AppColors.textOnDark),
  );

  Widget _texts(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Text(
          l10n.hrPresRegEveryoneMarked,
          textAlign: TextAlign.center,
          style: AppTypography.serifTitle.copyWith(
            color: AppColors.financeInk,
            fontSize: AppTypography.titleLarge.fontSize,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.hrPresRegDoneBody,
          textAlign: TextAlign.center,
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        if (widget.onValidate case final validate?) ...[
          const SizedBox(height: AppSpacing.lg),
          KubaButton(
            label: l10n.staffAttendanceValidateReport,
            icon: Icons.task_outlined,
            height: AppDimensions.minTouchTarget,
            onPressed: validate,
          ),
        ],
      ],
    );
  }
}
