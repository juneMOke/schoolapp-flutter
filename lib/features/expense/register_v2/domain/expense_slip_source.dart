import 'package:school_app_flutter/core/components/documents/printable_document.dart';

/// Le PDF du bon de sortie d'une dépense. Lève une erreur réseau telle
/// quelle : l'appelant la garde par `guardOnline`.
abstract interface class ExpenseSlipSource {
  Future<PrintableDocument> slip(String expenseId);
}
