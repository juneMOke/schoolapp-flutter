import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_ceremony_script.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/ceremony/palmares_ceremony_bars.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/ceremony/palmares_ceremony_settings_view.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/ceremony/palmares_ceremony_slide_view.dart';
import 'package:school_app_flutter/features/school/presentation/cubit/school_identity_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ouvre la cérémonie d'une classe en plein écran (R9, M7), en fondu. Elle
/// garde la classe chargée : une coupure de réseau ne l'interrompt pas.
void openPalmaresCeremony(
  BuildContext context,
  PalmaresProclamation proclamation,
  PalmaresClassBlock block,
) {
  // Tant que les rangs peuvent bouger, on ne proclame pas (Q4).
  if (proclamation.entete.provisoire) return;
  FocusManager.instance.primaryFocus?.unfocus();
  final school = context.read<SchoolIdentityCubit?>();
  final motion = resultsMotion(context);
  final page = PalmaresCeremony(
    block: block,
    period: proclamation.entete.base.cibleLibelle,
  );
  unawaited(
    Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        fullscreenDialog: true,
        transitionDuration: motion ? AppMotion.medium : Duration.zero,
        reverseTransitionDuration: motion ? AppMotion.medium : Duration.zero,
        pageBuilder: (_, _, _) => school == null
            ? page
            : BlocProvider.value(value: school, child: page),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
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

  /// Un défilement par écran : pendant le fondu, l'ancien et le nouveau
  /// vivent ensemble.
  final _scrolls = <int, ScrollController>{};

  static const _mark = '\u0000';

  @override
  void dispose() {
    for (final scroll in _scrolls.values) {
      scroll.dispose();
    }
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
    // Au bout, le bouton touché s'éteint : le clavier revient à la scène.
    if (_index == 0 || _index == slides.length - 1) _focus.requestFocus();
  }

  /// Une longue mention dépasse l'écran : ↑ et ↓ la font défiler.
  void _scroll(int way) {
    final scroll = _scrolls[_index];
    if (scroll == null || !scroll.hasClients) return;
    final position = scroll.position;
    final target = (position.pixels + way * position.viewportDimension / 2)
        .clamp(0.0, position.maxScrollExtent);
    if (resultsMotion(context)) {
      unawaited(
        scroll.animateTo(
          target,
          duration: AppMotion.layout,
          curve: AppMotion.outCurve,
        ),
      );
    } else {
      scroll.jumpTo(target);
    }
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
        key == LogicalKeyboardKey.enter) {
      // Sur un bouton, ces touches l'actionnent.
      if (!_focus.hasPrimaryFocus) return KeyEventResult.ignored;
      _move(1);
    } else if (key == LogicalKeyboardKey.arrowRight) {
      _move(1);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      _scroll(1);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      _scroll(-1);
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
    return Focus(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: _onKey,
      child: Scaffold(
        backgroundColor: AppColors.rpvCeremonyEdge,
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.4),
              radius: 1,
              colors: [AppColors.rpvCeremonyCenter, AppColors.rpvCeremonyEdge],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                PalmaresCeremonyTop(
                  // Tout en capitales, sauf le nom de la classe (« 7e A »).
                  title: [
                    l10n
                        .rplCeremonyHeader(_mark)
                        .toUpperCase()
                        .replaceFirst(_mark, widget.block.classe),
                    widget.period.toUpperCase(),
                  ].join(' · '),
                  position: slides == null
                      ? null
                      : '${_index + 1} / ${slides.length}',
                  onQuit: _quit,
                ),
                Expanded(
                  child: slides == null
                      ? PalmaresCeremonySettingsView(
                          block: widget.block,
                          period: widget.period,
                          settings: _settings,
                          onChanged: (s) => setState(() => _settings = s),
                          onStart: _start,
                        )
                      : _stage(slides[_index]),
                ),
                if (slides != null)
                  PalmaresCeremonyBottom(
                    progress: (_index + 1) / slides.length,
                    onBack: _index == 0 ? null : () => _move(-1),
                    onNext: _index == slides.length - 1 ? null : () => _move(1),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Toucher l'écran avance ; son premier tiers revient.
  Widget _stage(PalmaresSlide slide) => LayoutBuilder(
    builder: (context, c) => GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: (d) => _move(d.localPosition.dx < c.maxWidth / 3 ? -1 : 1),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: AnimatedSwitcher(
          duration: resultsMotion(context)
              ? AppMotion.blockRise
              : Duration.zero,
          child: SizedBox.expand(
            key: ValueKey(_index),
            child: PalmaresCeremonySlideView(
              slide: slide,
              controller: _scrolls.putIfAbsent(_index, ScrollController.new),
              block: widget.block,
              period: widget.period,
            ),
          ),
        ),
      ),
    ),
  );
}
