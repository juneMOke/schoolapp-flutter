import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_ceremony_script.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/ceremony/palmares_ceremony_settings_view.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/ceremony/palmares_ceremony_slide_view.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ouvre la cérémonie d'une classe en plein écran (P17). Elle garde la
/// classe chargée : une coupure de réseau ne l'interrompt pas.
void openPalmaresCeremony(
  BuildContext context,
  PalmaresProclamation proclamation,
  PalmaresClassBlock block,
) {
  FocusManager.instance.primaryFocus?.unfocus();
  unawaited(
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => PalmaresCeremony(
          block: block,
          period: proclamation.entete.base.cibleLibelle,
        ),
      ),
    ),
  );
}

class PalmaresCeremony extends StatefulWidget {
  final PalmaresClassBlock block;
  final String period;

  const PalmaresCeremony({
    super.key,
    required this.block,
    required this.period,
  });

  @override
  State<PalmaresCeremony> createState() => _PalmaresCeremonyState();
}

class _PalmaresCeremonyState extends State<PalmaresCeremony> {
  PalmaresCeremonySettings _settings = const PalmaresCeremonySettings();
  List<PalmaresSlide>? _slides;
  int _index = 0;
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _start() {
    setState(() {
      _slides = PalmaresCeremonyScript.of(widget.block, _settings);
      _index = 0;
    });
    _focus.requestFocus();
  }

  void _move(int step) {
    final slides = _slides;
    if (slides == null) return;
    setState(() => _index = (_index + step).clamp(0, slides.length - 1));
  }

  void _quit() => Navigator.of(context).maybePop();

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      _quit();
    } else if (_slides == null) {
      return KeyEventResult.ignored;
    } else if (key == LogicalKeyboardKey.space ||
        key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.enter) {
      _move(1);
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      _move(-1);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final slides = _slides;
    final motion = !(MediaQuery.maybeOf(context)?.disableAnimations ?? false);
    final ink = AppColors.textOnDark;
    return Focus(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: _onKey,
      child: Scaffold(
        backgroundColor: AppColors.bleuProfond,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppDimensions.spacingM),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        [
                          l10n.rplCeremonyHeader(widget.block.classe),
                          widget.period,
                          if (widget.block.provisoire)
                            l10n.rplStatusProvisional,
                        ].join(' · '),
                        style: AppTypography.labelLarge.copyWith(color: ink),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _quit,
                      icon: Icon(Icons.close, color: ink),
                      label: Text(
                        l10n.rplCeremonyQuit,
                        style: AppTypography.labelLarge.copyWith(color: ink),
                      ),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(
                          0,
                          AppDimensions.minTouchTarget,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (slides != null)
                // La barre de progression avance (spec §4.10).
                TweenAnimationBuilder<double>(
                  tween: Tween(end: (_index + 1) / slides.length),
                  duration: motion ? AppMotion.standard : Duration.zero,
                  curve: AppMotion.outCurve,
                  builder: (context, value, _) => LinearProgressIndicator(
                    value: value,
                    color: AppColors.orDoux,
                    backgroundColor: AppColors.stateHoverOnDark,
                  ),
                ),
              Expanded(
                child: slides == null
                    ? PalmaresCeremonySettingsView(
                        block: widget.block,
                        settings: _settings,
                        onChanged: (s) => setState(() => _settings = s),
                        onStart: _start,
                      )
                    : LayoutBuilder(
                        builder: (context, c) => GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapUp: (d) => _move(
                            d.localPosition.dx < c.maxWidth / 3 ? -1 : 1,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(
                              AppDimensions.spacingL,
                            ),
                            child: AnimatedSwitcher(
                              duration: motion
                                  ? AppMotion.entranceSlow
                                  : Duration.zero,
                              transitionBuilder: (child, a) => FadeTransition(
                                opacity: a,
                                child: ScaleTransition(
                                  scale: Tween(
                                    begin: 0.96,
                                    end: 1.0,
                                  ).animate(a),
                                  child: child,
                                ),
                              ),
                              child: PalmaresCeremonySlideView(
                                key: ValueKey(_index),
                                slide: slides[_index],
                                block: widget.block,
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
              if (slides != null) _controls(l10n, slides),
            ],
          ),
        ),
      ),
    );
  }

  Widget _controls(AppLocalizations l10n, List<PalmaresSlide> slides) {
    final ink = AppColors.textOnDark;
    final slide = slides[_index];
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.spacingS),
      child: Row(
        children: [
          IconButton(
            onPressed: _index == 0 ? null : () => _move(-1),
            tooltip: l10n.rplCeremonyBack,
            icon: Icon(Icons.chevron_left, color: ink),
          ),
          Expanded(
            child: Text(
              slide is PalmaresStudentSlide
                  ? '${slide.index} / ${slide.total}'
                  : l10n.rplCeremonyKeys,
              textAlign: TextAlign.center,
              style: AppTypography.labelMedium.copyWith(color: ink),
            ),
          ),
          IconButton(
            onPressed: _index == slides.length - 1 ? null : () => _move(1),
            tooltip: l10n.rplCeremonyNext,
            icon: Icon(Icons.chevron_right, color: ink),
          ),
        ],
      ),
    );
  }
}
