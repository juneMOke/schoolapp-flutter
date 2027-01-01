import 'package:school_app_flutter/core/theme/course_domain_tones.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';

/// Un cours de l'étape : ses lignes complètes, hors barème et à vérifier.
class CoteCourseItem {
  final CoteCours cours;
  final int done;
  final int invalid;
  final int alerts;

  /// Le maximum de la note de l'étape (« sur 20 »).
  final int max;

  const CoteCourseItem({
    required this.cours,
    required this.done,
    required this.max,
    this.invalid = 0,
    this.alerts = 0,
  });

  /// Un cours arrêté n'attend plus rien.
  bool completeFor(int students) =>
      cours.arrete || (done == students && invalid == 0);
}

/// Un domaine du bulletin et ses cours de l'étape, dans l'ordre du bulletin
/// (S11) ; la teinte suit la rotation des domaines de l'emploi du temps.
class CoteCourseDomain {
  /// `null` : une rubrique sans titre.
  final String? label;
  final CourseDomainTone tone;
  final List<CoteCourseItem> items;

  const CoteCourseDomain({
    required this.label,
    required this.tone,
    required this.items,
  });

  /// Les domaines de [classe] qui ont au moins un cours dans [items].
  static List<CoteCourseDomain> of(
    CoteClasse classe,
    List<CoteCourseItem> items,
  ) {
    final byId = {for (final i in items) i.cours.coursId: i};
    final placed = <String>{};
    final domains = <CoteCourseDomain>[];
    for (final (index, rubrique) in classe.rubriques.indexed) {
      final mine = [for (final c in rubrique.allCours) ?byId[c.coursId]];
      if (mine.isEmpty) continue;
      placed.addAll(mine.map((i) => i.cours.coursId));
      domains.add(
        CoteCourseDomain(
          label: rubrique.label,
          tone: CourseDomainTones.forIndex(index),
          items: mine,
        ),
      );
    }
    final rest = [
      for (final i in items)
        if (!placed.contains(i.cours.coursId)) i,
    ];
    if (rest.isNotEmpty) {
      domains.add(
        CoteCourseDomain(
          label: null,
          tone: CourseDomainTones.unknown,
          items: rest,
        ),
      );
    }
    return domains;
  }
}
