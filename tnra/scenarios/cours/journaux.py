"""Cours, vague 3 : Orga pédagogique ▸ Journal des enseignants, vu par la direction et vérifié dans la base du serveur.

Le lundi 11 est passé, le mardi 12 est en cours : seul le lundi se vise. Les scénarios se suivent dans l'ordre de `ordre`."""
import functools
import uuid

from scenarios import scenario
from scenarios.cours.gestes import (AUJOURDHUI, api, attend_base, cache, couper_reseau, lit, montre, ouvrir, outils, pause, poste,
                                    rendre_reseau)

JOURNAUX, LUNDI = "/home/op-journal", "2027-01-11"
REMARQUE, REPONSE, SUITE = "Complétez la fin de matinée", "C'est fait ce matin", "Merci, c'est parfait"


def direction(methode, chemin="", corps=None):
    return api(methode, "/academics/journaux" + chemin, corps, role="direction")


def semaine():
    return direction("GET", f"?semaine={LUNDI}")[1]


@functools.cache
def prof():
    import os
    return outils().base(f"select id from teachers where email = '{os.environ['TNRA_ENSEIGNANT_EMAIL']}'")


def ligne():
    return next(e for e in semaine()["enseignants"] if e["teacherId"] == prof())


def suivi(a, genre, champs="texte"):
    return a.base(f"select {champs} from journal_suivi where type = '{genre}' and teacher_id = '{prof()}' order by fait_le desc limit 1")


def ouvrir_fiche(a, attendu="Tous les enseignants", **q):
    ouvrir(a, JOURNAUX, attendu, enseignant=prof(), **q)


@scenario("J1 Journal des enseignants : la semaine égale le serveur", "op-journal", "direction", ordre=100)
def lire_semaine(a):
    ouvrir(a, JOURNAUX, "Tous les enseignants")
    lu = semaine()
    a.verifie(lu["enseignants"], "Aucun enseignant cette semaine.")
    for e in lu["enseignants"][:3]:
        montre(a, e["nom"])
        if e["dues"]:
            montre(a, f"{e['remplies']} sur {e['dues']}")
    a.capture("cours-j1-semaine")


@scenario("J2 Ouvrir un enseignant : ses séances du lundi égalent le serveur", "op-journal", "direction", ordre=101)
def lire_fiche(a):
    ouvrir_fiche(a, jour=LUNDI)
    montre(a, "Lundi 11 janvier")
    code, fiche = direction("GET", f"/{prof()}?semaine={LUNDI}")
    a.verifie(code == 200, f"Fiche refusée : {code} {fiche}")
    jour = next(j for j in fiche["jours"] if j["date"] == LUNDI)
    a.verifie(jour["lignes"], "Aucune séance le lundi 11.")
    for l in jour["lignes"]:
        montre(a, l["branche"], l["creneau"]["startTime"][:5])
    for c in fiche["avancement"][:2]:
        montre(a, c["branche"])
    a.capture("cours-j2-fiche")


@scenario("J3 Viser la journée, puis retirer le visa", "op-journal", "direction", ecrit=True, ordre=102)
def viser(a):
    ouvrir_fiche(a, jour=LUNDI)
    a.toucher("Viser la journée")
    montre(a, "Journée visée", "Retirer le visa")
    attend_base(a, lambda: suivi(a, "VISA", "jour || '|' || actif"), f"{LUNDI}|true", "le visa en base")
    a.capture("cours-j3-visee")
    # Le message de succès passe devant le bouton, le temps de s'effacer.
    a.attendre(lambda: a.textes().count("Journée visée") == 1, "le message qui s'efface")
    a.toucher("Retirer le visa")
    montre(a, "Journée à viser")
    attend_base(a, lambda: suivi(a, "VISA", "jour || '|' || actif"), f"{LUNDI}|false", "le visa retiré en base")
    a.ne_voit_plus("Visa retiré")


@scenario("J4 La journée en cours ne se vise pas", "op-journal", "direction", ordre=103)
def jour_en_cours(a):
    ouvrir_fiche(a, "Attendez la fin de la journée", jour=AUJOURDHUI)
    cache(a, "Viser la journée")


@scenario("J5 Une remarque part, l'enseignant répond, la direction reprend", "op-journal", "direction", ecrit=True, ordre=104)
def dialoguer(a):
    ouvrir_fiche(a, jour=LUNDI)
    a.toucher("Faire une remarque")
    montre(a, "Votre remarque sur la journée")
    a.taper(REMARQUE, champ=0)
    a.toucher("Envoyer", -1)
    montre(a, "envoyée, pas encore lue")
    attend_base(a, lambda: suivi(a, "REMARQUE"), REMARQUE, "la remarque en base")
    # La tablette de l'enseignant, sur un second poste.
    code, corps = api("POST", "/sync/academics/journal-suivi/reponses", {
        "authorId": poste()["id"], "id": str(uuid.uuid4()), "remarqueId": suivi(a, "REMARQUE", "id"), "texte": REPONSE,
        "clientCreatedAt": "2027-01-12T09:31:00Z"})
    a.verifie(code in (200, 201), f"Réponse refusée : {code} {corps}")
    ouvrir(a, JOURNAUX, "Réponses des enseignants", vue="replies")
    montre(a, REMARQUE, REPONSE)
    a.capture("cours-j5-reponses")
    a.toucher("Répondre")
    montre(a, "Votre réponse")
    a.taper(SUITE, champ=0)
    a.toucher("Répondre", -1)
    montre(a, "Aucune réponse à lire")
    attend_base(a, lambda: suivi(a, "REMARQUE"), SUITE, "la suite en base")
    attend_base(a, lambda: suivi(a, "REPONSE", "lu_le is not null"), "t", "la réponse lue en base")


@scenario("J6 Relancer : une fois par jour", "op-journal", "direction", ecrit=True, ordre=105)
def relancer(a):
    a.verifie(ligne()["manquantes"], "Rien à relancer pour cet enseignant.")
    ouvrir_fiche(a, jour=LUNDI)
    a.toucher("Relancer")
    montre(a, "Chacun reçoit la liste de ses propres séances")
    a.capture("cours-j6-relance")
    a.toucher("Relancer", -1)
    attend_base(a, lambda: suivi(a, "RELANCE", "jour || '|' || semaine"), f"{AUJOURDHUI}|{LUNDI}", "la relance en base")
    a.ne_voit_plus("Chacun reçoit la liste")
    pause(2)
    a.verifie("Relancer" not in lit(a), "Le bouton « Relancer » devrait avoir disparu.")


@scenario("J7 Hors connexion : l'écran le dit, et se reprend", "op-journal", "direction", ecrit=True, ordre=106)
def hors_connexion(a):
    try:
        couper_reseau(a)
        ouvrir(a, JOURNAUX)
        pause(3)
        cache(a, "La semaine de chacun")
        a.capture("cours-j7-hors-connexion")
    finally:
        rendre_reseau(a)
    ouvrir(a, JOURNAUX, "Tous les enseignants")


@scenario("J8 L'enseignant n'a pas le menu", "op-journal", "enseignant", ordre=107)
def sans_droit(a):
    a.aller("/home")
    a.aller(JOURNAUX)
    pause(3)
    cache(a, "La semaine de chacun")
    a.verifie(api("GET", "/academics/journaux")[0] == 403, "Le serveur devrait refuser la lecture à un enseignant.")
