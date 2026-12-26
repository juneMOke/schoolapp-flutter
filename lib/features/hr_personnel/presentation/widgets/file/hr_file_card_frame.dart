import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_contract_tone.dart';

/// Le cadre d'une carte d'agent : liseré haut et voile à la teinte du contrat.
/// Au survol elle monte de 3 px, son bord et son ombre prennent cette teinte ;
/// au focus du clavier, un contour or doux. Mouvement réduit : sans montée.
class HrFileCardFrame extends StatefulWidget {
  final StaffContractTone tone;
  final VoidCallback onTap;
  final Widget Function(BuildContext context, bool hovered) builder;

  const HrFileCardFrame({
    super.key,
    required this.tone,
    required this.onTap,
    required this.builder,
  });

  @override
  State<HrFileCardFrame> createState() => _HrFileCardFrameState();
}

class _HrFileCardFrameState extends State<HrFileCardFrame> {
  bool _hovered = false;
  bool _focused = false;

  static const double _shadowAlpha = 0.22;
  static const double _edgeAlpha = 0.45;
  static const double _stripeEndAlpha = 0.6;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final color = widget.tone.color;
    return AnimatedContainer(
      duration: still ? Duration.zero : AppMotion.medium,
      curve: AppMotion.outCurve,
      transform: Matrix4.translationValues(
        0,
        _hovered && !still ? -AppDimensions.motionHoverLift : 0,
        0,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brCard,
        border: Border.all(
          color: _hovered
              ? color.withValues(alpha: _edgeAlpha)
              : AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: _hovered
                ? color.withValues(alpha: _shadowAlpha)
                : AppColors.rtbPanelShadow,
            blurRadius: AppDimensions.motionLiftBlur,
            offset: const Offset(0, AppDimensions.motionLiftShadowY),
          ),
        ],
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: AppRadius.brCard,
        border: _focused
            ? Border.all(
                color: AppColors.orDoux,
                width: AppDimensions.motionFocusRing,
              )
            : null,
      ),
      child: ClipRRect(
        borderRadius: AppRadius.brCard,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: widget.onTap,
            onHover: (hovered) => setState(() => _hovered = hovered),
            onFocusChange: (focused) => setState(
              () => _focused =
                  focused &&
                  FocusManager.instance.highlightMode ==
                      FocusHighlightMode.traditional,
            ),
            child: Ink(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.center,
                  colors: [widget.tone.soft, AppColors.surfaceRaised],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    right: 0,
                    width: AppDimensions.hrFileCardGlow,
                    height: AppDimensions.hrFileCardGlow,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: Alignment.topRight,
                          radius: 1,
                          colors: [
                            color.withValues(
                              alpha: AppDimensions.hrFileCardGlowOpacity,
                            ),
                            color.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        height: AppDimensions.hrFileCardStripe,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              color,
                              color.withValues(alpha: _stripeEndAlpha),
                            ],
                          ),
                        ),
                      ),
                      widget.builder(context, _hovered),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
