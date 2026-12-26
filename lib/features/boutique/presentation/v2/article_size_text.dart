import 'package:school_app_flutter/features/boutique/domain/entities/article_size.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le nom d'une taille à l'écran : « 6 ans », « XL ». Une taille inconnue de
/// cette version, ou saisie librement avant la v2, s'affiche telle quelle.
String articleSizeText(AppLocalizations l10n, String size) {
  final age = ArticleSizes.ageOf(size);
  return age == null ? size : l10n.boutiqueSizeAge(age);
}

/// La taille sans son unité, là où la place manque : « 6 », « XL ».
String articleSizeShort(String size) => '${ArticleSizes.ageOf(size) ?? size}';
