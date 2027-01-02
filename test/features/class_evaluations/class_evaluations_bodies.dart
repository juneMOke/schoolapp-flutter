/// Les réponses du serveur, telles que le contrat les fige (§9, V1 à V3).
library;

import 'dart:convert';

Map<String, dynamic> ceClassroomBody() =>
    jsonDecode(r'''
{
  "classe": {"id": "u1", "nom": "7e CTEB A", "effectif": 18, "moyenne": 59.2, "notees": 56, "total": 68},
  "periode": {"id": "u2", "libelle": "Période 2"},
  "cours": [{
    "id": "u3", "branche": "Algèbre", "enseignant": {"id": "u4", "nom": "Ilunga Mpiana", "sexe": "M"},
    "notees": 5, "total": 6, "moyenne": 54.1, "ecart": -3.5, "auDessus50": 11, "notesEleves": 17, "signales": 4,
    "arreteLe": null,
    "dernieres": [{"id": "u5", "type": "INTERRO", "titre": "Interrogation 3", "date": "2027-01-12", "moyenne": 61.5, "notesPubliees": true}]
  }],
  "eleves": [{
    "id": "u6", "nom": "Kabeya Mwamba Jean", "sexe": "M", "coursNotes": 9,
    "cours": [{"coursId": "u7", "branche": "Algèbre", "pourcentage": 41.2, "motifs": ["SOUS_50", "BAISSE"], "baisse": -16.0, "absences": 0}]
  }],
  "aVenir": [{"id": "u8", "coursId": "u9", "branche": "Algèbre", "type": "DEVOIR", "titre": "Devoir 2", "date": "2027-01-19", "maxPoints": 20, "poids": 1, "brouillon": false}]
}
''')
        as Map<String, dynamic>;

Map<String, dynamic> ceCourseBody() =>
    jsonDecode(r'''
{
  "cours": {"id": "u1", "branche": "Algèbre", "classe": {"id": "u2", "nom": "7e CTEB A", "effectif": 18}, "enseignant": {"id": "u3", "nom": "Ilunga Mpiana", "sexe": "M"}, "moyenne": 54.1, "notees": 5, "total": 6, "signales": 4, "arreteLe": null},
  "periodes": [{
    "id": "u4", "libelle": "Période 2", "statut": "OUVERTE", "examen": false, "enCours": true,
    "evaluations": [{"id": "u5", "type": "INTERRO", "titre": "Interrogation 3", "date": "2027-01-12", "maxPoints": 20, "poids": 1, "notes": 17, "moyenne": 61.5, "brouillon": false, "notesPubliees": true}]
  }],
  "eleves": [{
    "id": "u6", "nom": "Kabeya Mwamba Jean", "sexe": "M", "rang": 14, "pourcentage": 41.2, "motifs": ["SOUS_50"], "baisse": null, "absences": 0,
    "parEvaluation": [{"evaluationId": "u7", "pourcentage": 45.0, "statut": "NOTEE"}]
  }]
}
''')
        as Map<String, dynamic>;

Map<String, dynamic> ceSheetBody() =>
    jsonDecode(r'''
{
  "id": "u1", "version": 4, "coursId": "u2", "branche": "Algèbre", "classe": {"id": "u3", "nom": "7e CTEB A", "effectif": 18}, "enseignant": {"id": "u4", "nom": "Ilunga Mpiana", "sexe": "M"},
  "type": "INTERRO", "titre": "Interrogation 3", "date": "2027-01-12", "dureeMinutes": 30, "maxPoints": 20, "poids": 1,
  "sousPeriodeId": "u5", "periodeScolaireId": null, "periode": "Période 2",
  "chapitres": [{"id": "u6", "titre": "Équations"}], "programme": ["Équations du premier degré"], "consignes": null,
  "heureLimite": null, "modeRemise": "EN_CLASSE", "depotTardifPermis": false,
  "questions": [{"id": "u7", "ordre": 1, "enonce": "Résoudre…", "points": 5, "reponseAttendue": "x = 2"}],
  "brouillon": false, "modifiable": false,
  "publication": {"sujet": null, "corrige": null, "notes": "2027-01-14T09:00:00Z"},
  "direction": {"par": "Mbuyi Kalala", "le": "2027-01-10T08:00:00Z", "geste": "CREATION"},
  "resultats": {"notes": 17, "moyenne": 61.5, "min": 20.0, "max": 95.0, "sous50": 4, "de50a69": 7, "des70": 6, "tranches": [0,0,1,1,2,3,4,3,2,1]},
  "comparaison": {"id": "u8", "titre": "Devoir 1"},
  "eleves": [{"id": "u9", "nom": "Kabeya Mwamba Jean", "sexe": "M", "points": 9.0, "pourcentage": 45.0, "statut": "NOTEE", "ecart": -5.0}],
  "precedente": "u10", "suivante": null
}
''')
        as Map<String, dynamic>;
