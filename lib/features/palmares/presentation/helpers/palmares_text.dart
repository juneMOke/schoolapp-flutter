import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_format.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_rankings.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/core/components/results/results_mention.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_scope.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un groupe de la liste de proclamation (P10) : une mention, ou « Sous le
/// seuil » quand [mention] est `null`.
typedef PalmaresMentionLines = ({
  ResultsMention? mention,
  List<PalmaresLine> lines,
});

/// Les écritures du palmarès. Le front ne calcule rien : il groupe ce que
/// le serveur a rangé et arrondit pour l'affichage.
abstract final class PalmaresText {
  /// Les mentions de la plus haute à la plus basse, puis « Sous le seuil ».
  static const order = <ResultsMention?>[
    ResultsMention.plusGrandeDistinction,
    ResultsMention.grandeDistinction,
    ResultsMention.distinction,
    ResultsMention.satisfaction,
    ResultsMention.passable,
    null,
  ];

  /// Le seuil d'entrée d'une mention (contrat RC §1.1) ; celui de la
  /// réussite pour « Sous le seuil ».
  static int threshold(ResultsMention? mention, int seuil) => switch (mention) {
    ResultsMention.passable => 50,
    ResultsMention.satisfaction => 60,
    ResultsMention.distinction => 70,
    ResultsMention.grandeDistinction => 80,
    ResultsMention.plusGrandeDistinction => 90,
    null => seuil,
  };

  /// Les classés groupés par mention, dans l'ordre du serveur à l'intérieur
  /// d'un groupe ; un groupe vide n'apparaît pas.
  static List<PalmaresMentionLines> groups(List<PalmaresLine> ranked) => [
    for (final mention in order)
      if (ranked.where((l) => l.mention == mention).toList() case final lines
          when lines.isNotEmpty)
        (mention: mention, lines: lines),
  ];

  /// « 1er », « 6e ex æquo » ; « — » pour un non classé.
  static String place(AppLocalizations l10n, int? place, bool exAequo) {
    if (place == null) return '—';
    final ordinal = l10n.palmaresOrdinal(place);
    return exAequo ? l10n.rplPlaceTied(ordinal) : ordinal;
  }

  /// « 78 % » : la spec affiche l'unité, l'impression garde la précision.
  /// Même arrondi que la liste et la fiche : 49,6 ne se lit pas « 50 ».
  static String percent(AppLocalizations l10n, double? value) =>
      value == null ? '—' : l10n.rclPercent(PalmaresFormat.unit(value));

  static String decision(AppLocalizations l10n, PalmaresDecision decision) =>
      switch (decision) {
        PalmaresDecision.passe => l10n.rplDecisionPass,
        PalmaresDecision.double_ => l10n.rplDecisionRepeat,
      };

  /// « TSHALA KASONGO Sarah ».
  static String name(String nom, String? postnom, String? prenom) => [
    nom,
    postnom,
    prenom,
  ].whereType<String>().where((p) => p.trim().isNotEmpty).join(' ');
}

/// Un élève classé hors de sa classe, au format du podium partagé.
ResultsStudent palmaresStudentOf(PalmaresRankedStudent s) => ResultsStudent(
  studentId: s.eleve.studentId,
  nom: s.eleve.nom,
  postnom: s.eleve.postnom,
  prenom: s.eleve.prenom,
  classroomId: s.classroomId,
  classe: s.classe,
  levelId: s.levelId,
  niveau: s.niveau,
  place: s.place,
  exAequo: s.exAequo,
  pourcentage: s.pourcentage,
);

/// « Classe 7e A · 7ème (CTEB) », sans le niveau quand il manque.
String palmaresClassTitle(AppLocalizations l10n, PalmaresClassBlock block) {
  final niveau = block.niveau;
  return niveau == null || niveau.isEmpty
      ? l10n.rplClassTitle(block.classe)
      : l10n.rplBlockTitle(block.classe, niveau);
}
