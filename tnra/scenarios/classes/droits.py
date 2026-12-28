"""Qui voit et fait quoi (DR1 à DR10), et la cohérence entre onglets."""
import re

from scenarios.classes.gestes import (LISTES, REPARTITION, TABLEAU, annee, api, base, cache, classes, cycle, deplacer_ailleurs, jeu, ligne, lire, lit,
                                      montre, niveau, ouvrir, ouvrir_niveau, places, scenario)

PAGE = "classes-droits"


@scenario("l'enseignant : ses classes seules, aucun téléphone (DR2, DR10)", PAGE, "enseignant", ordre=20)
def dr2(a):
    base(a)
    ouvrir(a, LISTES, "1ère primaire A", cycle=cycle("P1"))
    montre(a, "2ème primaire")
    cache(a, "1ère primaire B", "3ème primaire", "En attente")
    # Titulaire de la 3ème maternelle B sans y donner cours : elle est à lui, pas la A.
    ouvrir(a, LISTES, "3ème maternelle B", cycle=cycle("M3"))
    cache(a, "3ème maternelle A")
    ouvrir(a, LISTES, "KASENGA MBOMBO Grâce", **{"class": classes("P1")[0][0]})
    cache(a, "821 437 660", "82 143 7660", "821437660")
    prof = jeu().ENSEIGNANT
    corps = {"academicYearId": annee(), "classroomIds": [classes("P1")[0][0]], "model": "SIMPLE", "order": "ALPHABETICAL",
             "columns": ["PHONE"], "includeSuspended": False}
    code, _ = api("POST", "/classrooms/lists.pdf", corps, prof)
    a.verifie(code == 403, f"PDF avec téléphone : {code}")
    code, _ = api("POST", "/classrooms/lists.pdf", {**corps, "columns": ["GENDER"]}, prof)
    a.verifie(code == 200, f"PDF sans donnée personnelle : {code}")
    ouvrir(a, REPARTITION, re.compile("^Vous voyez vos classes"))
    cache(a, "À placer", "inscrits à placer")


@scenario("la comptabilité lit sans déplacer (DR1)", PAGE, "comptabilite", ordre=21)
def dr1(a):
    base(a)
    e, c = next(iter(places("P1").items()))
    autre = next(i for i, _ in classes("P1") if i != c)
    code, _ = deplacer_ailleurs("P1", [(e, c, autre)], qui=jeu().COMPTES["ACCOUNTANT"][0])
    a.verifie(code == 403, f"Déplacement par la comptabilité : {code}")
    a.verifie(places("P1")[e] == c, "L'élève a bougé.")


@scenario("le préfet répartit mais ne désactive pas (DR9)", PAGE, "prefet", ordre=22)
def dr9(a):
    base(a)
    ouvrir_niveau(a, "P1", "KASENGA MBOMBO Grâce")
    ouvrir(a, TABLEAU, "Tableau de bord des classes")


@scenario("changer d'école ne laisse rien de la précédente (DR4)", PAGE, "temoin", ordre=62)
def dr4(a):
    base(a)
    ouvrir(a, LISTES, "Listes d'élèves")
    cache(a, "1ère primaire A", "7ème (CTEB)")
    ouvrir(a, REPARTITION, "Répartition des élèves", level=niveau("P1"))
    montre(a, "Niveau introuvable")


@scenario("la Liste des élèves de Discipline choisit une classe (DR6)", PAGE, "discipline", ordre=23)
def dr6(a):
    base(a)
    ouvrir(a, "/home/disciplines-list", "RECHERCHER PAR")
    for liste, choix in (("Cycle", "Primaire"), ("Niveau", "1ère primaire"), ("Classe (optionnel)", "1ère primaire A")):
        x, y, l, h = ligne(a, liste)  # le champ est juste sous son libellé
        a.toucher_point(x + 200, y + h + 24)
        a.toucher(choix, -1)
    a.toucher("Rechercher", -1)
    famille = lire(f"select student_last_name from classroom_members where classroom_id = '{classes('P1')[0][0]}' "
                   "and status = 'ACTIVE' order by student_last_name, student_id limit 1")[0][0]
    montre(a, famille.upper())


@scenario("titulaire sans cours : la classe vient et part avec le titre (DR11)", PAGE, "enseignant", ecrit=True, ordre=40)
def dr11(a):
    base(a)
    ouvrir(a, LISTES, "3ème maternelle B", cycle=cycle("M3"))
    b_ = classes("M3")[1][0]
    prof = lire(f"select teacher_id from classrooms where id = '{b_}'")[0][0]
    a.verifie(lire(f"select count(*) from cours where classroom_id = '{b_}' and teacher_id = '{prof}'")[0][0] == "0",
              "Ce contrôle veut un titulaire sans cours dans sa classe.")
    a.relais.debrancher()
    try:
        ouvrir(a, LISTES, "3ème maternelle B", cycle=cycle("M3"))
    finally:
        a.relais.retablir()
    code, _ = api("PUT", f"/classrooms/{b_}/homeroom-teacher", {"teacherId": None})
    a.verifie(code == 200, f"Titulaire retiré : {code}")
    a.redemarrer()
    a.connexion("enseignant")
    ouvrir(a, LISTES, "1ère primaire A")
    a.attendre(lambda: "3ème maternelle B" not in lit(a) and "Maternelle" not in lit(a), "la classe retirée", 60)
    code, _ = api("PUT", f"/classrooms/{b_}/homeroom-teacher", {"teacherId": prof})
    a.verifie(code == 200, f"Titulaire remis : {code}")
