import 'package:flutter/foundation.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_document.dart';

/// Ce que la fenêtre de justification fera de la pièce **en enregistrant** :
/// fermée sans enregistrer, rien ne change.
class StaffAttachmentDraft extends ChangeNotifier {
  /// La pièce déjà jointe à l'ouverture de la fenêtre.
  final StaffAttendanceDocument? initial;
  CapturedDocument? _picked;
  bool _removed = false;

  StaffAttachmentDraft(this.initial);

  /// La pièce prise dans cette fenêtre, pas encore enregistrée.
  CapturedDocument? get picked => _picked;

  /// La pièce déjà jointe, tant qu'elle n'est ni retirée ni remplacée.
  StaffAttendanceDocument? get kept =>
      _removed || _picked != null ? null : initial;

  bool get isEmpty => _picked == null && kept == null;

  /// La pièce déjà jointe est à retirer, sans rien à sa place.
  bool get removesInitial => initial != null && _removed && _picked == null;

  void pick(CapturedDocument document) {
    _picked = document;
    notifyListeners();
  }

  void remove() {
    _picked = null;
    _removed = true;
    notifyListeners();
  }
}
