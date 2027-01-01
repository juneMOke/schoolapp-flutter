import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_cart.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_line.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_payer.dart';
import 'package:school_app_flutter/features/boutique/domain/repositories/boutique_cart_store.dart';

/// [BoutiqueCartStore] dans le stockage sécurisé : un panier porte des noms
/// d'élèves et le téléphone d'un parent. La clé porte l'utilisateur et l'école.
class SecureBoutiqueCartStore implements BoutiqueCartStore {
  static const _prefix = 'ui.boutique.cart';

  final FlutterSecureStorage _storage;
  final CurrentUserContext _currentUser;

  /// Ces lignes ont-elles déjà été vendues ? L'app a pu s'arrêter entre la
  /// vente et l'effacement du panier.
  final Future<bool> Function(List<String> lineKeys)? _alreadySold;

  /// Les écritures se suivent : la dernière demandée est la dernière posée.
  Future<void> _tail = Future.value();

  SecureBoutiqueCartStore({
    required FlutterSecureStorage storage,
    required CurrentUserContext currentUser,
    Future<bool> Function(List<String> lineKeys)? alreadySold,
  }) : _storage = storage,
       _currentUser = currentUser,
       _alreadySold = alreadySold;

  String get _key => '$_prefix.${_currentUser.ownerKey}';

  @override
  Future<BoutiqueCart> read({
    required String academicYearId,
    required List<BoutiqueArticle> articles,
  }) async {
    try {
      await _tail;
      final raw = await _storage.read(key: _key);
      final json = raw == null ? null : jsonDecode(raw);
      if (json is! Map || json.text('year') != academicYearId) {
        return const BoutiqueCart();
      }
      final byId = {for (final article in articles) article.id: article};
      final lines = json['lines'];
      final payer = json['payer'];
      final keys = [
        if (lines is List)
          for (final line in lines)
            if (line is Map) ?line.text('key'),
      ];
      if (await _alreadySold?.call(keys) ?? false) return const BoutiqueCart();
      return BoutiqueCart(
        francsInDollars: json.flag('francsInDollars') ?? false,
        payMode: CartPayMode.fromName(json.text('pay')),
        lines: lines is List
            ? [for (final line in lines) ?_line(line, byId)]
            : const [],
        payer: payer is Map
            ? CartPayer(
                lastName: payer.text('lastName') ?? '',
                middleName: payer.text('middleName') ?? '',
                firstName: payer.text('firstName') ?? '',
                phoneNumber: payer.text('phone') ?? '',
              )
            : const CartPayer(),
      );
    } catch (_) {
      return const BoutiqueCart();
    }
  }

  @override
  Future<void> write(BoutiqueCart cart, {required String academicYearId}) {
    // La clé et le contenu se figent maintenant : l'école peut changer avant
    // que l'écriture ne passe.
    final key = _key;
    final value = cart.isEmpty && cart.payer == const CartPayer()
        ? null
        : jsonEncode(_toJson(cart, academicYearId));
    return _tail = _tail.then((_) async {
      try {
        value == null
            ? await _storage.delete(key: key)
            : await _storage.write(key: key, value: value);
      } catch (_) {
        // Un stockage indisponible coûte la reprise du panier, pas la vente.
      }
    });
  }

  static CartLine? _line(Object? raw, Map<String, BoutiqueArticle> byId) {
    if (raw is! Map) return null;
    final article = byId[raw.text('article')];
    final key = raw.text('key');
    final quantity = raw.integer('quantity') ?? 0;
    if (article == null || key == null || quantity < 1) return null;
    final student = raw['student'];
    final studentId = student is Map ? student.text('id') : null;
    return CartLine(
      key: key,
      article: article,
      size: raw.text('size'),
      quantity: quantity,
      declaredLevelId: studentId == null ? raw.text('level') : null,
      beneficiary: student is Map && studentId != null
          ? CartBeneficiary(
              studentId: studentId,
              fullName: student.text('name') ?? '',
              schoolLevelId: student.text('level'),
              classroomLabel: student.text('classroom'),
            )
          : null,
    );
  }

  static Map<String, Object?> _toJson(BoutiqueCart cart, String year) => {
    'year': year,
    'pay': cart.payMode.name,
    'francsInDollars': cart.francsInDollars,
    'payer': {
      'lastName': cart.payer.lastName,
      'middleName': cart.payer.middleName,
      'firstName': cart.payer.firstName,
      'phone': cart.payer.phoneNumber,
    },
    'lines': [
      for (final line in cart.lines)
        {
          'key': line.key,
          'article': line.article.id,
          'size': line.size,
          'quantity': line.quantity,
          'level': line.declaredLevelId,
          if (line.beneficiary case final student?)
            'student': {
              'id': student.studentId,
              'name': student.fullName,
              'level': student.schoolLevelId,
              'classroom': student.classroomLabel,
            },
        },
    ],
  };
}
