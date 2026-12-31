"""Complète la recette du module Cours, au mardi 12 janvier 2027, 10:30.

À lancer par ./tnra/horloge/horloge.sh jeu cours. La base de départ (TNRA_BASE_SOURCE) apporte l'école,
l'enseignant, son emploi du temps et ses évaluations. S'ajoutent, par l'API : un enseignant sans cours, un
jour sans cours dans la semaine, une classe parallèle, et les chapitres d'un cours. Rejouable sans doublon."""
import os
from datetime import date

import agenda as outils

PARALLELE = "7ème Année B"
CONGE = date(2027, 1, 15)
CHAPITRES = (("Calcul littéral", "TERMINE", 4), ("Équations du premier degré", "EN_COURS", 6), ("Inéquations", "PLANIFIE", 5))


def compte(nom):
    return os.environ[f"TNRA_{nom}_EMAIL"]


def enseignant_sans_cours(direction):
    email = compte("SANSCOURS")
    if outils.base(f"select 1 from app_user where email = '{email}'"):
        return
    qui = {"email": email, "firstName": "Odile", "lastName": "Sanscours"}
    outils.appel("POST", "/users", {**qui, "password": outils.PASSE, "role": "TEACHER"}, direction)
    outils.appel("POST", "/teachers", {**qui, "middleName": "Témoin"}, direction)


def jour_sans_cours(direction):
    calendrier = outils.base("select id from school_calendars where status = 'PUBLISHED' and year_label = '2026-2027' "
                             f"and school_id = '{direction['ecole']}'")
    outils.envoyer(direction, [outils.evenement(calendrier, "conge", "BREAK", "Fête de l’école", CONGE)])


def classe_parallele(direction, enseignant):
    """Une seconde 7ème, où la même personne enseigne l'Algèbre, encore sans élève : un sujet s'y donne aussi."""
    modele, niveau, annee, cycle, bareme = outils.base(
        "select k.id, k.school_level_id, k.academic_year_id, n.level_group_id, l.grille_id from classrooms k join cours c on "
        "c.classroom_id = k.id join ligne_bareme l on l.id = c.ligne_bareme_id join branche b on b.id = l.branche_id join school_levels n on "
        f"n.id = k.school_level_id where b.nom = 'Algèbre' and k.name = '7ème Année' and k.school_id = '{direction['ecole']}'").split("|")
    outils.appel("POST", "/classrooms", {"schoolLevelGroupId": cycle, "schoolLevelId": niveau, "academicYearId": annee, "name": PARALLELE,
                                         "grilleId": bareme}, direction)
    ici = outils.base(f"select id from classrooms where name = '{PARALLELE}' and academic_year_id = '{annee}'")
    cours = outils.base("select c.id from cours c join ligne_bareme l on l.id = c.ligne_bareme_id join branche b on b.id = l.branche_id "
                        f"where c.classroom_id = '{ici}' and b.nom = 'Algèbre'")
    prof = outils.base(f"select id from teachers where email = '{enseignant['email']}'")
    outils.appel("PUT", f"/academics/cours/{cours}/teacher", {"teacherId": prof}, direction)
    print("   modèle", modele, "parallèle", ici)


def chapitres(enseignant):
    """Le cours d'Algèbre, celui des évaluations de la recette."""
    cours = outils.base(
        "select c.id from cours c join teachers t on t.id = c.teacher_id join ligne_bareme l on l.id = c.ligne_bareme_id "
        "join branche b on b.id = l.branche_id join classrooms k on k.id = c.classroom_id "
        f"where t.email = '{enseignant['email']}' and b.nom = 'Algèbre' and k.name = '7ème Année'")
    for n, (titre, statut, seances) in enumerate(CHAPITRES, 1):
        outils.appel("POST", "/sync/academics/chapitres", {"authorId": enseignant["id"], "chapitre": {
            "id": outils.ident(f"cours/chapitre/{n}"), "coursId": cours, "titre": titre, "resume": None, "statut": statut,
            "seances": seances, "sousPeriodeId": None, "strategies": ["Exercices gradués"], "clientUpdatedAt": outils.maintenant(),
            "objectifs": [{"id": outils.ident(f"cours/objectif/{n}"), "texte": f"Maîtriser : {titre.lower()}", "atteint": statut == "TERMINE"}],
            "blocs": []}}, enseignant)
    outils.egal("chapitres", outils.base(f"select count(*) from chapitre where cours_id = '{cours}'"), str(len(CHAPITRES)))


if __name__ == "__main__":
    outils.regler(outils.CIBLE.date(), outils.CIBLE.strftime("%H:%M"))
    direction_ = outils.connexion(compte("DIRECTION"))
    enseignant_sans_cours(direction_)
    jour_sans_cours(direction_)
    enseignant_ = outils.connexion(compte("ENSEIGNANT"))
    chapitres(enseignant_)
    classe_parallele(direction_, enseignant_)
    print("Cours de test prêts : un enseignant sans cours, un jour sans cours, une 7ème B, trois chapitres.")
