import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_query.dart';

/// La recherche de l'Encaissement telle qu'elle vit dans l'adresse (fiche
/// d'identité : cycle, classe, recherche) : un F5, un lien ou Précédent
/// rouvre la même liste. La frappe ne crée pas d'entrée d'historique
/// ([quietKeys]).
abstract final class CashierAddress {
  static const cycleParam = 'cycle';
  static const levelParam = 'classe';
  static const textParam = 'q';
  static const pageParam = 'page';

  static const keys = [cycleParam, levelParam, textParam, pageParam];

  static const quietKeys = {textParam, pageParam};

  static Map<String, String?> toParams(CashierQuery q) => {
    cycleParam: q.cycleId,
    levelParam: q.levelId,
    textParam: _text(q.text),
    pageParam: q.page > 0 ? '${q.page + 1}' : null,
  };

  static CashierQuery fromParams(Map<String, String?> v) {
    final page = int.tryParse(v[pageParam] ?? '');
    final cycle = _text(v[cycleParam] ?? '');
    return CashierQuery(
      cycleId: cycle,
      // Une classe sans son cycle ne tient pas : le cycle la porte (R1).
      levelId: cycle == null ? null : _text(v[levelParam] ?? ''),
      text: v[textParam] ?? '',
      page: page != null && page > 1 ? page - 1 : 0,
    );
  }

  static String? _text(String value) {
    final t = value.trim();
    return t.isEmpty ? null : t;
  }
}
