"""Cours, vague 1 : ce que lit l'enseignant, recompté dans la base (S1, S3, S8, états)."""
from scenarios import scenario
from scenarios.cours.gestes import (AUJOURDHUI, CONGE, DEMAIN, EDT, EVALUATIONS, JOURNAL, cache, cours, enseignant, evaluation, lignes, lit,
                                    montre, ouvrir)


def seances(a, jour):
    """Une par heure : la recette place deux classes à la même heure le mardi, et la grille n'en montre qu'une."""
    return lignes(a, "select distinct on (start_minute) subject_label, classroom_label from recurring_session where teacher_id = "
                     f"'{enseignant(a)}' and day_of_week = '{jour}' order by start_minute, classroom_label")


@scenario("S1 Emploi du temps : mes séances du jour, le congé, la semaine gardée", "timetable", "enseignant")
def emploi_du_temps(a):
    ouvrir(a, EDT, "Emploi du temps", vue="jour", jour=AUJOURDHUI)
    for matiere in {m for m, _ in seances(a, "TUE")}:
        montre(a, matiere)
    ouvrir(a, EDT, "Fête de l'école", vue="jour", jour=CONGE)
    ouvrir(a, EDT, "Emploi du temps", vue="semaine", semaine="2027-01-18")
    a.verifie("2027-01-18" in a.adresse(), f"La semaine n'est pas gardée : {a.adresse()}")


@scenario("S3 Mes évaluations : à faire et à venir égalent la base", "my-courses", "enseignant")
def compteurs(a):
    ouvrir(a, EVALUATIONS, "Par cours")
    moi = enseignant(a)
    avenir = a.base("select count(*) from evaluation e join cours c on c.id = e.cours_id where c.teacher_id = "
                    f"'{moi}' and e.eval_date > '{AUJOURDHUI}'")
    a.toucher("À venir")
    montre(a, "la plus proche en premier", "Équations")
    a.verifie(avenir in lit(a), f"{avenir} évaluation(s) à venir en base, absent de l'écran.")
    a.toucher("À faire")
    montre(a, "de la plus ancienne à la plus récente", "Factorisation", "Polynômes")
    cache(a, "Puissances")


@scenario("S8 Les notes d'une épreuve à venir sont fermées", "my-courses", "enseignant")
def notes_fermees(a):
    ouvrir(a, EVALUATIONS, cours=cours(), evaluation=evaluation(a, "Équations"), etape="notes")
    montre(a, "Vous saisirez les notes à partir de ce jour", "13 janvier")


@scenario("S14 Mon journal : une semaine d'avance, pas deux", "class-journal", "enseignant")
def une_semaine_d_avance(a):
    ouvrir(a, JOURNAL, "Journal de classe", jour="2027-01-19")
    montre(a, "Mardi 19 janvier")
    ouvrir(a, JOURNAL, "Journal de classe", jour="2027-01-26")
    cache(a, "Mardi 26 janvier")


@scenario("Mon journal : les séances du jour, celle en cours", "class-journal", "enseignant")
def journal_du_jour(a):
    ouvrir(a, JOURNAL, "Mardi 12 janvier")
    montre(a, *{m for m, _ in seances(a, "TUE")}, "En cours")
    ouvrir(a, JOURNAL, "Pas de cours", jour=CONGE)
    ouvrir(a, JOURNAL, "Mercredi 13 janvier", jour=DEMAIN)


@scenario("Un enseignant sans cours : chaque écran le dit", "my-courses", "sanscours")
def sans_cours(a):
    ouvrir(a, EVALUATIONS, "Aucun cours pour le moment")
    ouvrir(a, JOURNAL, "Aucun cours pour le moment")
    ouvrir(a, EDT, "Emploi du temps")


@scenario("S2 Toucher une séance de l'emploi du temps ouvre son journal", "timetable", "enseignant", ordre=2)
def seance_vers_journal(a):
    ouvrir(a, EDT, "Emploi du temps", vue="day", jour="TUE")
    a.toucher("Géographie")
    a.attendre(lambda: a.adresse().startswith(JOURNAL) and "seance=" in a.adresse(), "le journal de la séance")
    montre(a, "Géographie, 7ème Année")
