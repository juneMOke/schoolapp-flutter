import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Les lignes qui s'éclairent (§6.2) : en bleu au retour d'un dossier (M6),
/// en rouge après une désactivation (M7) ; celles qui quittent la liste
/// glissent d'abord hors d'elle (Q12). L'éclat s'éteint seul.
class FirstEnrollmentHighlight extends ChangeNotifier {
  Set<String> _ids = const {};
  Set<String> _leaving = const {};
  Color _color = AppColors.info;
  int _generation = 0;
  Timer? _timer;

  Set<String> get ids => _ids;

  /// La couleur du geste : info (retour d'un dossier), danger (désactivé).
  Color get color => _color;

  /// Change à chaque éclat : l'éclat d'une ligne déjà éclairée repart.
  int get generation => _generation;

  /// Les lignes qui glissent hors de la liste, avant qu'elle ne change.
  Set<String> get leaving => _leaving;

  /// La teinte de la ligne [enrollmentId], `null` si elle ne s'éclaire pas.
  Color? colorOf(String enrollmentId) =>
      _ids.contains(enrollmentId) || _leaving.contains(enrollmentId)
      ? _color
      : null;

  void light(Iterable<String> enrollmentIds, {Color color = AppColors.info}) {
    _ids = enrollmentIds.toSet();
    _color = color;
    _generation++;
    notifyListeners();
    _timer?.cancel();
    _timer = Timer(AppMotion.entrance + AppMotion.rowFlash, () {
      _ids = const {};
      notifyListeners();
    });
  }

  /// Fait glisser [enrollmentIds] hors de la liste, en rouge (M7), et rend
  /// la main quand ils sont sortis. [animate] faux (mouvement réduit) :
  /// tout de suite.
  Future<void> leave(Set<String> enrollmentIds, {required bool animate}) async {
    if (enrollmentIds.isEmpty) return;
    _leaving = enrollmentIds;
    _color = AppColors.error;
    _generation++;
    notifyListeners();
    if (animate) await Future<void>.delayed(AppMotion.rowLeave);
    _leaving = const {};
    // La liste se relit juste après : pas de rebâti entre-temps.
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
