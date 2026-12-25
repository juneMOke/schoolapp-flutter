import 'package:flutter/material.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La taille du suffixe d'un rang, et sa montée, en part du corps.
const _suffixScale = 0.6;
const _suffixRise = 0.35;

/// « 2ᵉ », « 1ᵉʳ » : le suffixe monte en exposant, comme sur le bulletin.
/// Composé, et non pris dans la police : Lora n'a pas ces lettres.
class CoteRankText extends StatelessWidget {
  final int rank;
  final TextStyle style;

  const CoteRankText(this.rank, {super.key, required this.style});

  static final _digits = RegExp(r'^\d+');

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context)!.coteRank(rank);
    final number = _digits.stringMatch(label) ?? label;
    final size = style.fontSize ?? DefaultTextStyle.of(context).style.fontSize!;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: number),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: Transform.translate(
              offset: Offset(0, -size * _suffixRise),
              child: Text(
                label.substring(number.length),
                style: style.copyWith(fontSize: size * _suffixScale),
                textScaler: TextScaler.noScaling,
              ),
            ),
          ),
        ],
      ),
      semanticsLabel: label,
      maxLines: 1,
      style: style,
    );
  }
}
