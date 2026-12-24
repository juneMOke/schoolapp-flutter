import 'package:flutter/material.dart';

/// Un texte dont les passages entre `**` sont en gras.
class BulletinsRichText extends StatelessWidget {
  final String text;
  final TextStyle style;

  const BulletinsRichText(this.text, {super.key, required this.style});

  static List<TextSpan> spans(String text) => [
    for (final (i, part) in text.split('**').indexed)
      TextSpan(
        text: part,
        style: i.isOdd ? const TextStyle(fontWeight: FontWeight.w700) : null,
      ),
  ];

  @override
  Widget build(BuildContext context) =>
      Text.rich(TextSpan(children: spans(text)), style: style);
}
