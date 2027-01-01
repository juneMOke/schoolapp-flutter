import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un texte de leçon où `[[1/2]]` se montre en vraie fraction, lue « 1 sur 2 ».
class FractionText extends StatelessWidget {
  final String text;
  final TextStyle style;

  const FractionText(this.text, {super.key, required this.style});

  static final _pattern = RegExp(r'\[\[([^\[\]/]+)/([^\[\]/]+)\]\]');

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];
    var at = 0;
    for (final m in _pattern.allMatches(text)) {
      if (m.start > at) spans.add(TextSpan(text: text.substring(at, m.start)));
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: MediaQuery.withNoTextScaling(
            child: _fraction(context, m.group(1)!.trim(), m.group(2)!.trim()),
          ),
        ),
      );
      at = m.end;
    }
    if (spans.isEmpty) return Text(text, style: style);
    if (at < text.length) spans.add(TextSpan(text: text.substring(at)));
    return Text.rich(TextSpan(children: spans), style: style);
  }

  /// Le texte autour applique déjà l'échelle : pas deux fois.
  Widget _fraction(BuildContext context, String top, String bottom) {
    final small = style.copyWith(
      fontSize: (style.fontSize ?? 0) * AppDimensions.crsChFractionPart,
      fontWeight: FontWeight.w600,
      height: 1.1,
    );
    return Semantics(
      label: AppLocalizations.of(context)!.crsChFraction(top, bottom),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs / 2),
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(top, style: small, textAlign: TextAlign.center),
              ColoredBox(
                color: style.color ?? AppColors.textPrimary,
                child: const SizedBox(height: 1.2),
              ),
              Text(bottom, style: small, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
