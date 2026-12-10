import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_selection.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La bascule de mode (spec §4.8) : deux grands boutons, icône et
/// sous-titre ; le fond bleu profond glisse vers le mode choisi, l'icône
/// passe à l'or. Au téléphone ([compact]) : pleine largeur, sans
/// sous-titres.
class CoteModeSwitch extends StatelessWidget {
  final CoteCourseSelection selection;
  final bool compact;

  const CoteModeSwitch({
    super.key,
    required this.selection,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      container: true,
      label: l10n.coteViewLabel,
      child: ListenableBuilder(
        listenable: selection,
        builder: (context, _) {
          final view = selection.view;
          final motion = resultsMotion(context);
          final options = [
            (
              CoteSaisieView.cours,
              Icons.format_list_bulleted_rounded,
              l10n.coteModeCourseTitle,
              l10n.coteModeCourseHint,
            ),
            (
              CoteSaisieView.eleve,
              Icons.person_outline_rounded,
              l10n.coteModeStudentTitle,
              l10n.coteModeStudentHint,
            ),
          ];
          final row = Row(
            mainAxisSize: compact ? MainAxisSize.max : MainAxisSize.min,
            children: [
              for (final (value, icon, title, hint) in options)
                Expanded(
                  child: _Option(
                    icon: icon,
                    title: title,
                    hint: compact ? null : hint,
                    selected: view == value,
                    onTap: () => selection.view = value,
                  ),
                ),
            ],
          );
          return Container(
            padding: const EdgeInsets.all(AppDimensions.coteModeInset),
            decoration: BoxDecoration(
              color: AppColors.coteModeRail,
              borderRadius: BorderRadius.circular(AppDimensions.coteModeRadius),
              border: Border.all(color: AppColors.border),
            ),
            child: _sized(
              compact,
              Stack(
                children: [
                  Positioned.fill(
                    child: AnimatedAlign(
                      duration: motion ? AppMotion.modeSwitch : Duration.zero,
                      curve: AppMotion.outCurve,
                      alignment: view == CoteSaisieView.cours
                          ? AlignmentDirectional.centerStart
                          : AlignmentDirectional.centerEnd,
                      child: FractionallySizedBox(
                        widthFactor: 0.5,
                        heightFactor: 1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.bleuProfond,
                            borderRadius: BorderRadius.circular(
                              AppDimensions.coteModeRadius -
                                  AppDimensions.coteModeInset,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: AppColors.rtbPanelShadow,
                                blurRadius: AppDimensions.rtbSegmentShadowBlur,
                                offset: Offset(
                                  0,
                                  AppDimensions.rtbSegmentShadowY,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  row,
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Les deux boutons à la largeur du plus large ; pleine largeur au téléphone.
Widget _sized(bool compact, Widget child) =>
    compact ? child : IntrinsicWidth(child: child);

class _Option extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? hint;
  final bool selected;
  final VoidCallback onTap;

  const _Option({
    required this.icon,
    required this.title,
    required this.hint,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final motion = resultsMotion(context);
    final duration = motion ? AppMotion.modeSwitch : Duration.zero;
    final radius = BorderRadius.circular(
      AppDimensions.coteModeRadius - AppDimensions.coteModeInset,
    );
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: selected ? null : onTap,
        borderRadius: radius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingM - AppDimensions.spacingXS,
              vertical: AppDimensions.spacingS,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: duration,
                  width: AppDimensions.coteModeIconTile,
                  height: AppDimensions.coteModeIconTile,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.coteModeIconTileOn
                        : AppColors.surfaceRaised,
                    borderRadius: BorderRadius.circular(
                      AppDimensions.coteModeIconRadius,
                    ),
                  ),
                  child: TweenAnimationBuilder<Color?>(
                    tween: ColorTween(
                      end: selected ? AppColors.orDoux : AppColors.bleuProfond,
                    ),
                    duration: duration,
                    builder: (context, color, _) => Icon(
                      icon,
                      size: AppDimensions.coteModeIcon,
                      color: color,
                    ),
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingS),
                Flexible(
                  child: AnimatedDefaultTextStyle(
                    duration: duration,
                    // Fondu dans le style du thème : la famille (Inter) reste.
                    style: DefaultTextStyle.of(context).style
                        .merge(AppTextStyles.bodyStrong)
                        .copyWith(
                          color: selected
                              ? AppColors.textOnDark
                              : AppColors.textSecondary,
                        ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (hint != null)
                          Text(
                            hint!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              color: selected
                                  ? AppColors.coteModeHintOn
                                  : AppColors.textMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
