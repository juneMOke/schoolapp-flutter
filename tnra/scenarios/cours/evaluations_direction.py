"""Cours, vague 3 : la direction crée, modifie et annonce une évaluation sur le cours d'un enseignant.

Ils se suivent dans l'ordre de `ordre` : chacun part de ce que le précédent laisse."""
import json
import uuid

from scenarios import scenario
from scenarios.cours.ecriture import eleves
from scenarios.cours.evaluations_classe import PAGE, classe
from scenarios.cours.gestes import (AUJOURDHUI, EVALUATIONS, SEPTIEME, SEPTIEME_B, api, attend_base, cache, continuer, couper_reseau, cours,
                                    dater, lignes, montre, ouvrir, parent, rendre_reseau)

JOUR = "2027-01-27"


def creee(a, champ="id"):
    return a.base(f"select {champ} from evaluation where cours_id = '{cours()}' and eval_date = '{JOUR}' and direction_geste is not null")


def suivi(ici):
    code, corps = api("GET", f"/academics/evaluations/{ici}/suivi", role="direction")
    assert code == 200, f"Lecture refusée : {code} {corps}"
    return corps


def reecrire(a, ici, **changements):
    """La fiche telle que le serveur la rend, avec ces changements, envoyée d'un autre poste de la direction."""
    lu = suivi(ici)
    corps = {c: lu[c] for c in ("version", "type", "date", "poids", "sousPeriodeId", "periodeScolaireId", "titre", "dureeMinutes", "programme",
                                "consignes", "maxPoints", "questions", "heureLimite", "modeRemise", "depotTardifPermis")}
    corps |= {"chapitreIds": [c["id"] for c in lu["chapitres"]]} | changements
    code, rendu = api("PUT", f"/academics/evaluations/{ici}/direction", corps, role="direction")
    a.verifie(code == 200, f"Modification refusée : {code} {rendu}")
    return rendu


def question(points):
    return [{"id": str(uuid.uuid4()), "enonce": "Résoudre 2x + 3 = 7.", "points": points, "reponseAttendue": "x = 2"}]


@scenario("W1 La direction crée un brouillon pour deux classes", "op-eval", "direction", ecrit=True, ordre=140)
def creer(a):
    ouvrir(a, PAGE, "Nouvelle évaluation", classe=classe(), cours=cours())
    a.toucher("Nouvelle évaluation")
    montre(a, "Pour quelles classes, et quand ?")
    a.toucher(SEPTIEME_B, -1)
    dater(a, "jj/mm/aaaa", "27/01/2027", place=0)
    dater(a, "jj/mm/aaaa", "28/01/2027", place=-1)
    a.capture("eval-w1-classes")
    continuer(a)
    a.toucher("Annoncer", -1)
    montre(a, "Complétez d'abord le sujet")
    a.toucher("Garder en brouillon")
    montre(a, "2 brouillons créés")
    lues = lignes(a, "select k.name, e.brouillon, e.eval_date, e.direction_geste, e.source_evaluation_id is not null from evaluation e join cours c "
                     "on c.id = e.cours_id join classrooms k on k.id = c.classroom_id where e.direction_geste is not null "
                     f"and e.eval_date in ('{JOUR}', '2027-01-28') order by e.eval_date")
    a.verifie(lues == [[SEPTIEME, "t", JOUR, "CREATION", "f"], [SEPTIEME_B, "t", "2027-01-28", "CREATION", "t"]], f"En base : {lues}")


@scenario("W2 La direction modifie sa fiche, le sujet reste entier", "op-eval", "direction", ecrit=True, ordre=141)
def modifier(a):
    ici = creee(a)
    maximum = suivi(ici)["maxPoints"]
    reecrire(a, ici, questions=question(maximum), consignes="Calculatrice interdite.")
    ouvrir(a, PAGE, "Modifier", classe=classe(), cours=cours(), evaluation=ici)
    montre(a, "a modifié cette évaluation")
    a.toucher("Modifier")
    montre(a, "Modifier l'évaluation")
    a.capture("eval-w2-modifier")
    continuer(a)
    a.toucher("Enregistrer", -1)
    montre(a, "Évaluation à jour")
    lu = suivi(ici)
    a.verifie((len(lu["questions"]), lu["consignes"], lu["date"]) == (1, "Calculatrice interdite.", JOUR), f"La fiche a perdu quelque chose : {lu}")


@scenario("W3 Annoncée, le parent la voit ; repassée en brouillon, non", "op-eval", "direction", ecrit=True, ordre=142)
def annoncer(a):
    ici = creee(a)
    portail = parent(a, eleves(a)[0])
    a.verifie(ici not in json.dumps(portail("evaluations")), "Le parent voit déjà le brouillon.")
    ouvrir(a, PAGE, "Annoncer", classe=classe(), cours=cours(), evaluation=ici)
    a.toucher("Annoncer")
    montre(a, "Repasser en brouillon")
    attend_base(a, lambda: creee(a, "brouillon, direction_geste"), "f|ANNONCE", "l'annonce en base")
    a.verifie(ici in json.dumps(portail("evaluations")), "Le parent ne voit pas l'évaluation annoncée.")
    a.capture("eval-w3-annoncee")
    a.toucher("Repasser en brouillon")
    attend_base(a, lambda: creee(a, "brouillon, direction_geste"), "t|BROUILLON", "le brouillon en base")
    a.verifie(ici not in json.dumps(portail("evaluations")), "Le parent voit encore l'évaluation.")
    montre(a, "Annoncer")
    a.toucher("Annoncer")
    attend_base(a, lambda: creee(a, "brouillon"), "f", "l'annonce en base")


@scenario("W4 Modifiée par un autre : rien n'est écrasé", "op-eval", "direction", ecrit=True, ordre=143)
def concurrence(a):
    ici = creee(a)
    ouvrir(a, PAGE, "Repasser en brouillon", classe=classe(), cours=cours(), evaluation=ici)
    reecrire(a, ici, consignes="Règle autorisée.")
    a.toucher("Repasser en brouillon")
    montre(a, "a changé entre-temps")
    a.capture("eval-w4-concurrence")
    a.verifie(creee(a, "brouillon, consignes") == "f|Règle autorisée.", "Le geste de l'autre poste a été écrasé.")


@scenario("W5 L'enseignant la reçoit, et sait qui l'a écrite", "my-courses", "enseignant", ecrit=True, ordre=144)
def chez_enseignant(a):
    ici = creee(a)
    ouvrir(a, EVALUATIONS, cours=cours(), evaluation=ici, etape="sujet")
    montre(a, "a modifié cette évaluation", "Par la direction", "Résoudre 2x + 3 = 7.")
    a.capture("eval-w5-enseignant")


@scenario("W6 Un maximum changé pendant la saisie : la note hors ligne est refusée, et dite", "my-courses", "enseignant", ecrit=True, ordre=145)
def maximum_change(a):
    ici = str(uuid.uuid4())
    periode = suivi(creee(a))["sousPeriodeId"]
    code, corps = api("POST", "/academics/evaluations/direction", {"evaluations": [{"coursId": cours(), "questions": question(20), "evaluation": {
        "id": ici, "type": "INTERRO", "date": AUJOURDHUI, "maxPoints": 20, "poids": 1, "sousPeriodeId": periode, "titre": "Interrogation du jour"}}]},
        role="direction")
    a.verifie(code == 200, f"Création refusée : {code} {corps}")
    ouvrir(a, EVALUATIONS, "Saisie des notes", cours=cours(), evaluation=ici, etape="notes")
    couper_reseau(a)
    try:
        a.taper("12", champ=a.champs().index(""))
        a.toucher("Enregistrer", -1)
        reecrire(a, ici, maxPoints=40, questions=question(40))
    finally:
        rendre_reseau(a)
    montre(a, "Le maximum a changé : 12 à ressaisir", "Sur 40", "0 sur 17", delai=60)
    a.capture("eval-w6-maximum")
    a.verifie(a.base(f"select count(*) from note_evaluation where evaluation_id = '{ici}' and points_obtenus is not null") == "0",
              "Le 12 sur 20 est devenu un 12 sur 40.")
    a.taper("12", champ=a.champs().index(""))
    a.toucher("Enregistrer", -1)
    attend_base(a, lambda: a.base(f"select points_obtenus::float from note_evaluation where evaluation_id = '{ici}' and points_obtenus is not null"), "12",
                "la note retapée sur le nouveau maximum")


@scenario("W7 Sans le droit, le serveur refuse les gestes", "op-eval", "enseignant", ordre=146)
def sans_droit(a):
    ici = creee(a)
    for methode, chemin, corps in (("GET", f"cours/{cours()}/evaluations/preparation", None), ("PUT", f"evaluations/{ici}/direction/annonce",
                                                                                                {"version": 0, "annoncee": False})):
        code = api(methode, f"/academics/{chemin}", corps)[0]
        a.verifie(code == 403, f"Le serveur devrait refuser {chemin} à un enseignant : {code}.")
    cache(a, "Nouvelle évaluation")


@scenario("W8 Un seul examen par semestre, des interrogations sans limite", "op-eval", "direction", ecrit=True, ordre=147)
def un_examen(a):
    code, lu = api("GET", f"/academics/cours/{cours()}/evaluations/preparation", role="direction")
    assert code == 200, f"Préparation refusée : {code} {lu}"
    periodes = lu["cours"][0]["periodes"]
    semestre = next(p for p in periodes if p.get("examen"))
    courante = next(p for p in periodes if not p.get("examen"))

    def envoyer(genre, **rattachement):
        return api("POST", "/academics/evaluations/direction", {"evaluations": [{"coursId": cours(), "questions": [], "evaluation": {
            "id": str(uuid.uuid4()), "type": genre, "date": JOUR, "maxPoints": 20, "poids": 1, "brouillon": True, "titre": genre} | rattachement}]},
            role="direction")

    if not semestre["evaluations"]:
        code, corps = envoyer("EXAMEN", periodeScolaireId=semestre["periodeScolaireId"])
        a.verifie(code == 200, f"Le premier examen est refusé : {code} {corps}")
    code, corps = envoyer("EXAMEN", periodeScolaireId=semestre["periodeScolaireId"])
    a.verifie(code == 422 and "MAX_REACHED" in json.dumps(corps), f"Le deuxième examen devrait être refusé : {code} {corps}")
    for rang in range(3):
        code, corps = envoyer("INTERRO", sousPeriodeId=courante["id"])
        a.verifie(code == 200, f"Interrogation {rang + 1} du même jour refusée : {code} {corps}")
    ouvrir(a, PAGE, "Nouvelle évaluation", classe=classe(), cours=cours())
    a.toucher("Nouvelle évaluation")
    montre(a, "Pour quelles classes, et quand ?")
    a.toucher("Examen", -1)
    dater(a, "jj/mm/aaaa", "27/01/2027", place=0)
    montre(a, "L'examen de cette classe existe déjà")
    a.capture("eval-w8-examen")
