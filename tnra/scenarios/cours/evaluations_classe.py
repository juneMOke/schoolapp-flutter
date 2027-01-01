"""Cours, vague 3 : Orga pédagogique ▸ Évaluations, lues par la direction. Les chiffres sont recalculés depuis la base."""
import functools
import re

from scenarios import scenario
from scenarios.cours.gestes import (ALGEBRE, api, cache, couper_reseau, cours, lignes, montre, ouvrir, outils, pause, rendre_reseau)

PAGE = "/home/op-eval"
COMPTE = "('NOTEE', 'ABSENT_NON_JUSTIFIE')"


@functools.cache
def classe():
    return outils().base(f"select classroom_id from cours where id = '{cours()}'")


def lue(chemin, role="direction"):
    code, corps = api("GET", f"/academics/{chemin}", role=role)
    assert code == 200, f"Lecture refusée : {chemin} {code} {corps}"
    return corps


def de_classe():
    return lue(f"classes/{classe()}/evaluations")


def notes(a, condition):
    """{évaluation: [pourcentages]} des élèves présents dans la classe ; une absence non justifiée y vaut 0."""
    lues = {}
    for evaluation, pourcent in lignes(a, f"""
        select e.id, 100 * coalesce(n.points_obtenus, 0) / e.max_points from evaluation e join cours c on c.id = e.cours_id
        join note_evaluation n on n.evaluation_id = e.id join classroom_members m on m.student_id = n.student_id
        and m.classroom_id = c.classroom_id and m.status = 'ACTIVE'
        where not e.brouillon and n.statut in {COMPTE} and {condition}"""):
        lues.setdefault(evaluation, []).append(float(pourcent))
    return lues


def pareil(a, vu, attendu, quoi):
    a.verifie(vu is not None and abs(vu - attendu) < 0.02, f"{quoi} : {vu} au lieu de {attendu:.2f}")


def notee(a):
    """La dernière évaluation notée du cours d'Algèbre : son identifiant et ses pourcentages."""
    lues = notes(a, f"e.cours_id = '{cours()}'")
    ici = a.base(f"select id from evaluation where id in ({', '.join(repr(i) for i in lues)}) order by eval_date desc, created_at desc limit 1")
    return ici, lues[ici]


@scenario("V1 Évaluations d'une classe : les comptes de la base", "op-eval", "direction", ordre=130)
def lire_classe(a):
    ouvrir(a, PAGE, "Les cours à surveiller d'abord", classe=classe())
    corps = de_classe()
    total = int(a.base(f"select count(*) from evaluation e join cours c on c.id = e.cours_id where c.classroom_id = '{classe()}' and not e.brouillon"))
    notees = len(notes(a, f"c.classroom_id = '{classe()}'"))
    a.verifie((corps["classe"]["notees"], corps["classe"]["total"]) == (notees, total),
              f"Le serveur dit {corps['classe']}, la base {notees} sur {total}.")
    montre(a, corps["classe"]["nom"], f"{notees} sur {total} évaluations notées", ALGEBRE)
    a.capture("eval-v1-classe")
    ouvrir(a, PAGE, "Prochaines évaluations", classe=classe(), vue="upcoming")
    montre(a, corps["aVenir"][0]["branche"] if corps["aVenir"] else "Aucune évaluation")


@scenario("V2 Élèves en difficulté : ceux que la base désigne", "op-eval", "direction", ordre=131)
def lire_eleves(a):
    corps = de_classe()
    periode = corps["periode"]["id"]
    faibles = {e for e, in lignes(a, f"""
        select n.student_id from evaluation e join note_evaluation n on n.evaluation_id = e.id join cours c on c.id = e.cours_id
        join classroom_members m on m.student_id = n.student_id and m.classroom_id = c.classroom_id and m.status = 'ACTIVE'
        where e.cours_id = '{cours()}' and e.sous_periode_id = '{periode}' and not e.brouillon and n.statut in {COMPTE}
        group by 1 having sum(coalesce(n.points_obtenus, 0)) < sum(e.max_points) / 2""")}
    vus = {e["id"] for e in corps["eleves"] for c in e["cours"] if c["coursId"] == cours() and "SOUS_50" in c["motifs"]}
    assez = len(notes(a, f"e.cours_id = '{cours()}' and e.sous_periode_id = '{periode}'")) >= 2
    a.verifie(vus == (faibles if assez else set()), f"Sous 50 % : le serveur {len(vus)}, la base {len(faibles)} (jugeable : {assez}).")
    print(f"     {len(corps['eleves'])} élèves signalés, {len(vus)} sous 50 % en Algèbre")
    ouvrir(a, PAGE, "Élèves en difficulté", classe=classe(), vue="students")
    montre(a, corps["eleves"][0]["nom"] if corps["eleves"] else "Aucun élève à signaler")
    a.capture("eval-v2-eleves")
    if corps["eleves"]:
        a.toucher(corps["eleves"][0]["nom"])
        montre(a, corps["eleves"][0]["cours"][0]["branche"], "1 sur")
        a.capture("eval-v2-apercu")


@scenario("V3 Un cours : ses périodes, sa courbe, ses élèves", "op-eval", "direction", ordre=132)
def lire_cours(a):
    corps, lues = lue(f"cours/{cours()}/evaluations/suivi"), notes(a, f"e.cours_id = '{cours()}'")
    toutes = [e for p in corps["periodes"] for e in p["evaluations"]]
    a.verifie(len(lues) > 2, "Le banc n'a plus d'évaluations notées en Algèbre.")
    for e in toutes:
        if e["id"] in lues:
            pareil(a, e["moyenne"], sum(lues[e["id"]]) / len(lues[e["id"]]), f"Moyenne de {e['titre']}")
        else:
            a.verifie(e["moyenne"] is None, f"{e['titre']} a une moyenne sans note.")
    ouvrir(a, PAGE, "Élèves", classe=classe(), cours=cours())
    montre(a, ALGEBRE, next(p["libelle"] for p in corps["periodes"] if p["evaluations"]), next(e["titre"] for e in toutes))
    a.capture("eval-v3-periodes")
    a.toucher("Évolution")
    montre(a, "Comparer avec un élève", "Moyenne de la classe")
    a.capture("eval-v3-evolution")
    a.toucher("Élèves", -1)
    montre(a, "Alphabétique")
    a.toucher("Alphabétique")
    montre(a, corps["eleves"][0]["nom"])
    a.capture("eval-v3-eleves")


@scenario("V4 Une évaluation : sujet, résultats et notes, sans rien à modifier", "op-eval", "direction", ordre=133)
def lire_evaluation(a):
    ici, pourcents = notee(a)
    corps = lue(f"evaluations/{ici}/suivi")
    pareil(a, corps["resultats"]["moyenne"], sum(pourcents) / len(pourcents), "Moyenne de l'évaluation")
    a.verifie(corps["resultats"]["sous50"] == sum(p < 50 for p in pourcents), "Le nombre d'élèves sous 50 % diffère de la base.")
    a.verifie(sum(corps["resultats"]["tranches"]) == len(pourcents), "La répartition ne compte pas chaque élève noté.")
    ouvrir(a, PAGE, "Répartition des notes", classe=classe(), cours=cours(), evaluation=ici)
    montre(a, corps["titre"], "Dans l'année")
    a.capture("eval-v4-resultats")
    a.toucher("Notes", -1)
    montre(a, "Notes des élèves", corps["eleves"][0]["nom"], f"Tous ({len(corps['eleves'])})")
    a.verifie(not a.champs(), "La direction a un champ de saisie sous les yeux.")
    a.capture("eval-v4-notes")
    a.toucher("Sujet")
    montre(a, re.compile("questions?|sujet", re.I))
    a.capture("eval-v4-sujet")


@scenario("V5 Un brouillon de l'enseignant reste à lui", "op-eval", "direction", ecrit=True, ordre=134)
def brouillon(a):
    avant = de_classe()["classe"]["total"]
    periode = a.base(f"select sous_periode_id from evaluation where cours_id = '{cours()}' and sous_periode_id is not null order by eval_date desc limit 1")
    code, corps = api("POST", f"/academics/cours/{cours()}/evaluations",
                      {"type": "INTERRO", "date": "2027-01-21", "maxPoints": 10, "sousPeriodeId": periode, "brouillon": True})
    a.verifie(code in (200, 201), f"Création refusée : {code} {corps}")
    ici = a.base(f"select id from evaluation where cours_id = '{cours()}' and eval_date = '2027-01-21'")
    a.verifie(a.base(f"select brouillon from evaluation where id = '{ici}'") == "t", "L'évaluation n'est pas née en brouillon.")
    a.verifie(de_classe()["classe"]["total"] == avant, "Le brouillon est compté.")
    a.verifie(ici not in str(lue(f"cours/{cours()}/evaluations/suivi")), "Le brouillon est dans la liste du cours.")
    code = api("GET", f"/academics/evaluations/{ici}/suivi", role="direction")[0]
    a.verifie(code == 404, f"Le brouillon s'ouvre : {code}.")
    ouvrir(a, PAGE, classe=classe(), cours=cours(), evaluation=ici)
    pause(3)
    cache(a, "Répartition des notes", "21 janvier")
    a.capture("eval-v5-introuvable")


@scenario("V6 Hors connexion : l'écran le dit, et se reprend", "op-eval", "direction", ecrit=True, ordre=135)
def hors_connexion(a):
    try:
        couper_reseau(a)
        ouvrir(a, PAGE)
        montre(a, "Hors connexion")
        cache(a, "Les cours à surveiller d'abord")
        a.capture("eval-v6-hors-connexion")
    finally:
        rendre_reseau(a)
    ouvrir(a, PAGE, "Les cours à surveiller d'abord", classe=classe())


@scenario("V7 L'enseignant n'a pas le menu, et le serveur refuse", "op-eval", "enseignant", ordre=136)
def sans_droit(a):
    a.aller("/home")
    a.aller(PAGE)
    pause(3)
    cache(a, "Les évaluations d'une classe")
    ici = a.base(f"select id from evaluation where cours_id = '{cours()}' limit 1")
    for chemin in (f"classes/{classe()}/evaluations", f"cours/{cours()}/evaluations/suivi", f"evaluations/{ici}/suivi"):
        code = api("GET", f"/academics/{chemin}")[0]
        a.verifie(code == 403, f"Le serveur devrait refuser {chemin} à un enseignant : {code}.")
