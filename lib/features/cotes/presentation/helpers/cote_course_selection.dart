import 'package:flutter/foundation.dart';

/// Les deux façons de saisir : la fiche d'un cours (tous les élèves, une
/// étape), ou le bulletin d'un élève (tous les cours).
enum CoteSaisieView { cours, eleve }

/// Ce que montre la saisie par cours : la vue, le cours et l'étape. Vit dans
/// l'adresse ; `null` laisse l'écran choisir le premier cours, la première
/// étape à finir.
class CoteCourseSelection extends ChangeNotifier {
  CoteSaisieView _view;
  String? _coursId;
  String? _unitId;

  CoteCourseSelection({
    CoteSaisieView view = CoteSaisieView.cours,
    String? coursId,
    String? unitId,
  }) : _view = view,
       _coursId = coursId,
       _unitId = unitId;

  CoteSaisieView get view => _view;
  String? get coursId => _coursId;
  String? get unitId => _unitId;

  /// Une autre classe : le cours et l'étape repartent de la première à finir.
  void resetPlace() {
    if (_coursId == null && _unitId == null) return;
    _coursId = null;
    _unitId = null;
    notifyListeners();
  }

  set view(CoteSaisieView value) {
    if (value == _view) return;
    _view = value;
    notifyListeners();
  }

  set coursId(String? value) {
    if (value == _coursId) return;
    _coursId = value;
    notifyListeners();
  }

  set unitId(String? value) {
    if (value == _unitId) return;
    _unitId = value;
    notifyListeners();
  }
}
