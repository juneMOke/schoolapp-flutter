import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
// Livré avec flutter_localizations (dépendance transitive).
// ignore: depend_on_referenced_packages
import 'package:intl/date_symbol_data_local.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_history_texts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

void main() {
  late AppLocalizations l10n;

  setUpAll(() async {
    await initializeDateFormatting('fr');
    l10n = lookupAppLocalizations(const Locale('fr'));
  });

  test('confirmation : date longue à l’heure, puis l’auteur tel quel', () {
    final e = DossierHistoryEntry(
      kind: DossierHistoryKind.confirmed,
      at: DateTime(2026, 9, 5, 15, 45),
      author: const DossierAuthor(id: 'u', name: 'Bofunda Alain'),
    );
    final t = DossierHistoryTexts(l10n);
    expect(t.title(e), 'Inscription confirmée');
    expect(t.sub(e), '5 septembre 2026 à 15h45 · Bofunda Alain');
  });

  test('modification locale : sans auteur, en attente de synchronisation', () {
    final e = DossierHistoryEntry(
      kind: DossierHistoryKind.edited,
      at: DateTime(2026, 12, 17, 9, 5),
      sections: const [DossierSection.address],
      pending: true,
    );
    final sub = DossierHistoryTexts(l10n).sub(e);
    expect(sub, '17 décembre 2026 à 9h05 · en attente de synchronisation');
  });

  test('encaissement : jour seul, « Caisse »', () {
    final e = DossierHistoryEntry(
      kind: DossierHistoryKind.feeReceived,
      at: DateTime(2026, 9, 5),
      dateOnly: true,
      amountCents: 6000,
      currency: 'USD',
    );
    final t = DossierHistoryTexts(l10n);
    expect(t.title(e), 'Frais d’inscription : 60 \$ reçus');
    expect(t.sub(e), '5 septembre 2026 · Caisse');
  });
}
