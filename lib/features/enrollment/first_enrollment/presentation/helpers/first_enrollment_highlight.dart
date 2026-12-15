import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Les lignes qui s'éclairent (§6) : au retour d'un dossier, après une
/// désactivation. L'éclat s'éteint seul.
class FirstEnrollmentHighlight extends ChangeNotifier {
  Set<String> _ids = const {};
  Timer? _timer;

  Set<String> get ids => _ids;

  void light(Iterable<String> enrollmentIds) {
    _ids = enrollmentIds.toSet();
    notifyListeners();
    _timer?.cancel();
    _timer = Timer(AppMotion.changedCellHighlight, () {
      _ids = const {};
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
