"""Cours, vague 3 : Orga pédagogique ▸ Cours, les cours d'une classe, vus par la direction et vérifiés dans la base du serveur."""
import functools
import os

from scenarios import scenario
from scenarios.cours.gestes import api, attend_base, cache, couper_reseau, montre, ouvrir, outils, pause, rendre_reseau

COURS = "/home/op-cours"


def direction(methode, chemin, corps=None):
    return api(methode, "/academics" + chemin, corps, role="direction")


@functools.cache
def classe():
    """La classe d'un cours de l'enseignant du banc."""
    return outils().base("select c.classroom_id from cours c join teachers t on t.id = c.teacher_id "
                         f"where t.email = '{os.environ['TNRA_ENSEIGNANT_EMAIL']}' order by c.id limit 1")


def lue():
    code, corps = direction("GET", f"/classes/{classe()}/cours")
    assert code == 200, f"Lecture refusée : {code} {corps}"
    return corps


def tous():
    return [c for d in lue()["domaines"] for c in d["cours"]]


def ecrire(cours, enseignant, heures):
    return direction("PUT", f"/cours/{cours['id']}/affectation",
                     {"teacherId": enseignant, "weeklyHours": heures, "version": cours["version"]})


def en_base(a, cours):
    return a.base(f"select coalesce(teacher_id::text, '-') || '|' || coalesce(heures_hebdo::text, '-') from cours where id = '{cours['id']}'")


def ouvrir_classe(a, attendu="Rangés comme sur le bulletin", **q):
    ouvrir(a, COURS, attendu, classe=classe(), **q)


def une_heure_de_plus(a, heures):
    """Le « + », à droite des heures : il n'a pas de texte."""
    x, y, l, h, _ = [v for v in a.lignes() if v[4].strip() == f"{heures} h"][-1]
    a.toucher_point(x + l // 2 + 63, y + h // 2)
    montre(a, f"{heures + 1} h")


def premier():
    """Un cours avec enseignant, ses heures posées à 4 si personne ne les a fixées."""
    cours = next(c for c in tous() if c["enseignant"])
    if not cours["heures"] or cours["heures"] >= 10:
        code, cours = ecrire(cours, cours["enseignant"]["id"], 4)
        assert code == 200, f"Préparation refusée : {code} {cours}"
    return cours


@scenario("L1 Cours d'une classe : la liste égale le serveur", "op-cours", "direction", ordre=120)
def lire_liste(a):
    ouvrir_classe(a)
    corps = lue()
    montre(a, corps["classe"]["nom"])
    domaine = corps["domaines"][0]
    montre(a, domaine["label"] or "Autres cours", domaine["cours"][0]["branche"])
    a.capture("cours-l1-liste")
    sans = [c for c in tous() if not c["enseignant"]]
    ouvrir(a, COURS, "Cours à attribuer", classe=classe(), vue="toAssign")
    montre(a, sans[0]["branche"] if sans else "Chaque cours a son enseignant")


@scenario("L2 L'adresse d'un cours ouvre sa fenêtre", "op-cours", "direction", ordre=121)
def lire_cours(a):
    cours = premier()
    ouvrir(a, COURS, "h par semaine dans l’école", classe=classe(), cours=cours["id"])
    montre(a, cours["branche"], cours["enseignant"]["nom"], "Barème", f"Sur {cours['bareme']['periode']}")
    a.capture("cours-l2-apercu")


@scenario("L3 Une heure de plus, enregistrée en base", "op-cours", "direction", ecrit=True, ordre=122)
def changer_heures(a):
    cours = premier()
    qui, heures = cours["enseignant"]["id"], cours["heures"]
    ouvrir(a, COURS, "h par semaine dans l’école", classe=classe(), cours=cours["id"])
    a.toucher("Modifier", -1)
    montre(a, "Qui l’enseigne", "Choisir plus tard")
    une_heure_de_plus(a, heures)
    a.capture("cours-l3-modifier")
    a.toucher("Enregistrer")
    attend_base(a, lambda: en_base(a, cours), f"{qui}|{heures + 1}", "les heures en base")
    a.ne_voit_plus("Qui l’enseigne")
    montre(a, "Rangés comme sur le bulletin")


@scenario("L4 Retirer l'enseignant, puis le remettre", "op-cours", "direction", ecrit=True, ordre=123)
def retirer(a):
    cours = premier()
    qui = cours["enseignant"]["id"]
    try:
        ouvrir(a, COURS, "h par semaine dans l’école", classe=classe(), cours=cours["id"])
        a.toucher("Modifier", -1)
        montre(a, "Choisir plus tard")
        a.toucher("Choisir plus tard")
        a.toucher("Enregistrer")
        attend_base(a, lambda: en_base(a, cours), f"-|{cours['heures']}", "l'enseignant retiré en base")
        reste = a.base(f"select count(*) from recurring_session where cours_id = '{cours['id']}' and teacher_id is not null")
        a.verifie(reste == "0", f"{reste} séances gardent l'ancien titulaire.")
    finally:
        frais = next(c for c in tous() if c["id"] == cours["id"])
        code, corps = ecrire(frais, qui, cours["heures"])
    a.verifie(code == 200, f"Remise en place refusée : {code} {corps}")


@scenario("L5 Modifié par un autre : rien n'est écrasé", "op-cours", "direction", ecrit=True, ordre=124)
def concurrence(a):
    cours = premier()
    qui, heures = cours["enseignant"]["id"], cours["heures"]
    ouvrir(a, COURS, "h par semaine dans l’école", classe=classe(), cours=cours["id"])
    a.toucher("Modifier", -1)
    montre(a, "Choisir plus tard")
    une_heure_de_plus(a, heures)
    autre = heures - 1 if heures > 1 else heures + 2
    code, corps = ecrire(cours, qui, autre)
    a.verifie(code == 200, f"Le geste de l'autre poste est refusé : {code} {corps}")
    a.toucher("Enregistrer")
    montre(a, "modifié par quelqu’un d’autre")
    a.verifie(en_base(a, cours) == f"{qui}|{autre}", "Le geste de l'autre poste a été écrasé.")
    a.capture("cours-l5-concurrence")


@scenario("L6 Hors connexion : l'écran le dit, et se reprend", "op-cours", "direction", ecrit=True, ordre=125)
def hors_connexion(a):
    try:
        couper_reseau(a)
        ouvrir(a, COURS)
        pause(3)
        cache(a, "Rangés comme sur le bulletin")
        a.capture("cours-l6-hors-connexion")
    finally:
        rendre_reseau(a)
    ouvrir_classe(a)


@scenario("L7 L'enseignant n'a pas le menu", "op-cours", "enseignant", ordre=126)
def sans_droit(a):
    a.aller("/home")
    a.aller(COURS)
    pause(3)
    cache(a, "Les cours d’une classe")
    code = api("GET", f"/academics/classes/{classe()}/cours")[0]
    a.verifie(code == 403, f"Le serveur devrait refuser la lecture à un enseignant : {code}.")


@scenario("J9 Cours ▸ Journal de classe mène la direction au Journal des enseignants", "op-journal", "direction", ordre=108)
def redirection(a):
    ouvrir(a, "/home/class-journal", "Tous les enseignants", jour="2027-01-06")
    montre(a, "4 au 9 janvier")
