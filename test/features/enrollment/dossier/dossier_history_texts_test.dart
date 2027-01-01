import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
// Livré avec flutter_localizations (dépendance transitive).
// ignore: depend_on_referenced_packages
import 'package:intl/date_symbol_data_local.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_history_texts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_texts.dart';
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

  // R7 : l'entrée de la tablette dit « aujourd'hui à {heure} · Vous ».
  test('geste de la tablette, le jour même : « aujourd’hui à … · Vous »', () {
    final now = DateTime(2026, 12, 17, 18);
    final e = DossierHistoryEntry(
      kind: DossierHistoryKind.edited,
      at: DateTime(2026, 12, 17, 9, 5),
      sections: const [DossierSection.address],
      pending: true,
      mine: true,
    );
    final sub = DossierHistoryTexts(l10n, now: () => now).sub(e);
    expect(sub, 'aujourd’hui à 9h05 · Vous · en attente de synchronisation');
  });

  test('geste de la tablette, un autre jour : la date longue · Vous', () {
    final e = DossierHistoryEntry(
      kind: DossierHistoryKind.edited,
      at: DateTime(2026, 12, 16, 9, 5),
      sections: const [DossierSection.address],
      pending: true,
      mine: true,
    );
    final sub = DossierHistoryTexts(
      l10n,
      now: () => DateTime(2026, 12, 17, 8),
    ).sub(e);
    expect(sub, startsWith('16 décembre 2026 à 9h05 · Vous'));
  });

  // D7 : un instant UTC s'affiche à l'heure de la tablette. Sous un fuseau
  // décalé (TZ=Africa/Kinshasa), 23h30 UTC tombe le lendemain.
  test('instant UTC près de minuit : jour et heure de la tablette', () {
    final utc = DateTime.utc(2026, 9, 5, 23, 30);
    final local = utc.toLocal();
    final texts = DossierTexts(l10n);
    final expected =
        '${l10n.pdLongDate(DateTime(local.year, local.month, local.day))} à '
        '${local.hour}h${local.minute.toString().padLeft(2, '0')}';
    expect(texts.when(utc), expected);
    expect(
      texts.when(utc, dateOnly: true),
      l10n.pdLongDate(DateTime(local.year, local.month, local.day)),
    );
  });

  test('date sans heure : le jour ne bouge pas, même passée en UTC', () {
    final day = DateTime.parse('2026-09-02');
    final texts = DossierTexts(l10n);
    expect(texts.longDate(day), '2 septembre 2026');
    expect(texts.longDate(day.toUtc()), '2 septembre 2026');
    expect(texts.when(day.toUtc(), dateOnly: true), '2 septembre 2026');
  });

  test('arriéré sans libellé : pas de double espace', () {
    final texts = DossierTexts(l10n);
    expect(
      texts.arrear(
        const DossierArrear(label: '', currency: 'USD', remainingCents: 12000),
      ),
      'Arriérés : ${DossierTexts.money(12000, 'USD')} dus',
    );
    expect(
      texts.arrear(
        const DossierArrear(
          label: '2025-2026',
          currency: 'USD',
          remainingCents: 12000,
        ),
      ),
      'Arriérés 2025-2026 : ${DossierTexts.money(12000, 'USD')} dus',
    );
  });
}
