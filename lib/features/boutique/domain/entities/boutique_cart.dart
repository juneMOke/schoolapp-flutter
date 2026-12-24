import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_line.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_payer.dart';

/// Le panier d'une vente au comptoir, en espèces. Immuable : chaque geste rend
/// un nouveau panier.
class BoutiqueCart extends Equatable {
  final List<CartLine> lines;
  final CartPayer payer;

  /// Le client règle en francs (R7) : toute la vente, jamais une partie.
  final bool francsChosen;

  /// Ce que le client tend, en centimes de la devise payée. `null` : non
  /// saisi, il est facultatif (R8).
  final int? receivedCents;

  const BoutiqueCart({
    this.lines = const [],
    this.payer = const CartPayer(),
    this.francsChosen = false,
    this.receivedCents,
  });

  bool get isEmpty => lines.isEmpty;

  /// Somme des quantités, pas le nombre de lignes.
  int get articleCount => lines.fold(0, (sum, line) => sum + line.quantity);

  /// Les exemplaires dont le prix attend un élève ou un niveau.
  int get unpricedCount => lines
      .where((line) => !line.isResolved)
      .fold(0, (sum, line) => sum + line.quantity);

  int get unresolvedLines => lines.where((line) => !line.isResolved).length;

  /// Le prix de grille du panier, par devise. Une ligne sans prix compte pour
  /// zéro : elle bloque l'encaissement par ailleurs.
  MoneyBag get totals => MoneyBag.sumBy(
    lines,
    (line) => Money.parse(line.lineTotalInCents ?? 0, line.article.currency),
  );

  /// Un article tarifé en francs se paie en francs, et entraîne le panier.
  bool get francsForced => lines.any(
    (line) => CurrencyCode.normalize(line.article.currency) == CurrencyCode.cdf,
  );

  bool get paysInFrancs => francsChosen || francsForced;

  int quantityOfArticle(String articleId) => lines
      .where((line) => line.article.id == articleId)
      .fold(0, (sum, line) => sum + line.quantity);

  int quantityOfSize(String articleId, String? size) => lines
      .where((line) => line.article.id == articleId && line.size == size)
      .fold(0, (sum, line) => sum + line.quantity);

  /// Ajoute les quantités choisies, une ligne par taille ; une ligne identique
  /// déjà au panier les absorbe (R4).
  BoutiqueCart add(
    BoutiqueArticle article, {
    required Map<String?, int> quantities,
    CartBeneficiary? beneficiary,
    required String Function() keyOf,
  }) {
    final next = [...lines];
    for (final MapEntry(key: size, value: quantity) in quantities.entries) {
      if (quantity <= 0) continue;
      final added = CartLine(
        key: keyOf(),
        article: article,
        size: size,
        beneficiary: beneficiary,
        quantity: quantity,
      );
      final index = next.indexWhere(added.matches);
      if (index < 0) {
        next.add(added);
      } else {
        next[index] = next[index].copyWith(
          quantity: next[index].quantity + quantity,
        );
      }
    }
    return _copy(lines: next);
  }

  BoutiqueCart removeLine(String key) => _copy(
    lines: [
      for (final line in lines)
        if (line.key != key) line,
    ],
  );

  /// Descendre sous 1 retire la ligne (I4).
  BoutiqueCart setQuantity(String key, int quantity) => quantity < 1
      ? removeLine(key)
      : _mapLine(key, (line) => line.copyWith(quantity: quantity));

  /// L'élève emporte son niveau : le niveau choisi à la main s'efface.
  BoutiqueCart setBeneficiary(String key, CartBeneficiary beneficiary) =>
      _mapLine(
        key,
        (line) =>
            line.copyWith(beneficiary: beneficiary, clearDeclaredLevel: true),
      );

  BoutiqueCart clearBeneficiary(String key) =>
      _mapLine(key, (line) => line.copyWith(clearBeneficiary: true));

  /// Sans effet sur une ligne qui porte un élève : son niveau fait foi.
  BoutiqueCart setDeclaredLevel(String key, String? levelId) => _mapLine(
    key,
    (line) => line.beneficiary != null
        ? line
        : line.copyWith(
            declaredLevelId: levelId,
            clearDeclaredLevel: levelId == null,
          ),
  );

  /// Les prix du catalogue courant. Un article qui vient d'en sortir garde sa
  /// ligne : la caissière la voit et décide.
  BoutiqueCart withArticles(List<BoutiqueArticle> articles) {
    final byId = {for (final article in articles) article.id: article};
    return _copy(
      lines: [
        for (final line in lines) line.copyWith(article: byId[line.article.id]),
      ],
    );
  }

  BoutiqueCart withPayer(CartPayer payer) => _copy(payer: payer);

  /// Changer de devise vide le montant reçu (R7).
  BoutiqueCart withFrancs(bool francs) =>
      BoutiqueCart(lines: lines, payer: payer, francsChosen: francs);

  BoutiqueCart withReceived(int? cents) => BoutiqueCart(
    lines: lines,
    payer: payer,
    francsChosen: francsChosen,
    receivedCents: cents,
  );

  /// Repart vide ; la devise reste (R12).
  BoutiqueCart cleared() => BoutiqueCart(francsChosen: francsChosen);

  BoutiqueCart _copy({List<CartLine>? lines, CartPayer? payer}) {
    final next = BoutiqueCart(
      lines: lines ?? this.lines,
      payer: payer ?? this.payer,
      francsChosen: francsChosen,
      receivedCents: receivedCents,
    );
    // Un article en francs vient de changer la devise payée : le montant reçu
    // était saisi dans l'autre.
    return next.paysInFrancs == paysInFrancs ? next : next.withReceived(null);
  }

  BoutiqueCart _mapLine(String key, CartLine Function(CartLine) transform) =>
      _copy(
        lines: [
          for (final line in lines)
            if (line.key == key) transform(line) else line,
        ],
      );

  @override
  List<Object?> get props => [lines, payer, francsChosen, receivedCents];
}
