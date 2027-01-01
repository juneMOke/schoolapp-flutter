import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Où en est l'enregistrement automatique d'une saisie.
enum SaveState {
  /// Rien n'est encore enregistré (le brouillon n'existe pas).
  idle,

  /// Une écriture est en vol : le point pulse.
  saving,

  /// La dernière écriture a réussi.
  saved,
}

/// Un point et une phrase qui disent l'état de l'enregistrement automatique
/// (né avec l'assistant d'inscription v2, R3). Le texte vient de l'appelant ;
/// [onDark] pour une barre sombre. La pulsation s'arrête quand le système
/// réduit les animations.
class SaveStateIndicator extends StatefulWidget {
  final SaveState state;
  final String text;
  final bool onDark;
  final int maxLines;

  const SaveStateIndicator({
    super.key,
    required this.state,
    required this.text,
    this.onDark = false,
    this.maxLines = 2,
  });

  @override
  State<SaveStateIndicator> createState() => _SaveStateIndicatorState();
}

class _SaveStateIndicatorState extends State<SaveStateIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: AppMotion.savePulse,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(SaveStateIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (widget.state == SaveState.saving && !reduce) {
      if (!_pulse.isAnimating) _pulse.repeat(reverse: true);
    } else {
      _pulse
        ..stop()
        ..value = 1;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Color get _dot => switch (widget.state) {
    SaveState.idle =>
      widget.onDark ? AppColors.presenceMarkOnBannerMuted : AppColors.textMuted,
    SaveState.saving => AppColors.orDoux,
    SaveState.saved =>
      widget.onDark ? AppColors.asstSavedOnDark : AppColors.vertSavane,
  };

  @override
  Widget build(BuildContext context) {
    final ink = widget.onDark
        ? AppColors.presenceMarkOnBannerMuted
        : AppColors.textSecondary;
    return Semantics(
      liveRegion: true,
      label: widget.text,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeTransition(
            opacity: Tween<double>(begin: 0.35, end: 1).animate(_pulse),
            child: Container(
              width: AppDimensions.saveStateDot,
              height: AppDimensions.saveStateDot,
              decoration: BoxDecoration(color: _dot, shape: BoxShape.circle),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              widget.text,
              maxLines: widget.maxLines,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(color: ink),
            ),
          ),
        ],
      ),
    );
  }
}
