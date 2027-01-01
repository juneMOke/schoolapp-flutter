import 'package:flutter/material.dart';

/// Le texte, avec [strong] en gras là où ils apparaissent (montants, classes).
TextSpan assistantBoldParts(String text, List<String> strong) {
  final spans = <TextSpan>[];
  var rest = text;
  while (rest.isNotEmpty) {
    final hits = [
      for (final s in strong)
        if (s.isNotEmpty && rest.contains(s)) (rest.indexOf(s), s),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    if (hits.isEmpty) {
      spans.add(TextSpan(text: rest));
      break;
    }
    final (at, hit) = hits.first;
    if (at > 0) spans.add(TextSpan(text: rest.substring(0, at)));
    spans.add(
      TextSpan(
        text: hit,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
    rest = rest.substring(at + hit.length);
  }
  return TextSpan(children: spans);
}
