"""Cours, vague 2 : Orga pédagogique ▸ Programmes, vu par la direction et vérifié dans la base du serveur.

Le programme de Mathématiques de la 7ème part des trois chapitres écrits en v1 (jeu `cours`), repris au démarrage
du serveur. Les scénarios se suivent dans l'ordre de `ordre`."""
import functools

from scenarios import scenario
from scenarios.cours.gestes import (ALGEBRE, api, attend_base, cache, couper_reseau, cours, lignes, lit, montre, ouvrir, outils, poste,
                                    rendre_reseau)

PROGRAMMES = "/home/op-prog"
PROPORTIONS, SUITES = "Les proportions", "Suites de nombres"


@functools.cache
def niveau():
    return outils().base(f"select k.school_level_id from cours c join classrooms k on k.id = c.classroom_id where c.id = '{cours()}'")


@functools.cache
def annee():
    return outils().base(f"select k.academic_year_id from cours c join classrooms k on k.id = c.classroom_id where c.id = '{cours()}'")


def direction(methode, chemin, corps=None):
    return api(methode, "/academics/programmes" + chemin, corps, role="direction")


def liste():
    return direction("GET", f"?academicYearId={annee()}&schoolLevelId={niveau()}")[1]


@functools.cache
def maths():
    """Le programme qui porte le cours d'Algèbre."""
    return outils().base("select distinct p.programme_id from programme_chapitre p join chapitre c on c.titre = p.titre where "
                         f"c.cours_id = '{cours()}'")


def programme():
    return direction("GET", f"/{maths()}")[1]


def chapitre(titre):
    return next((c for c in programme()["chapitres"] if c["titre"] == titre), None)


def ouvrir_maths(a, attendu="Chapitres", **q):
    ouvrir(a, PROGRAMMES, attendu, niveau=niveau(), programme=maths(), **q)


def branche(a):
    """L'Algèbre, celle du cours de l'enseignant, dans la liste des sous-branches."""
    a.toucher("Choisir", -1)
    a.toucher(ALGEBRE, -1)


def monter(a, titre):
    """La flèche du haut, au bout de la ligne du chapitre : elle n'a pas de texte."""
    x, y, w, h, _ = next(l for l in a.lignes() if l[4] == titre)
    a.toucher_point(1309, y + h)


def periode(rang):
    return programme()["periodes"][rang - 1]


def nouveau(titre, lecons, place=1):
    p = programme()
    return direction("POST", f"/{maths()}/chapitres", {
        "revision": p["revision"], "ligneBaremeId": p["sousBranches"][0]["ligneBaremeId"], "titre": titre,
        "sousPeriodeId": p["periodes"][place]["id"], "lecons": [{"titre": t} for t in lecons]})


@scenario("P1 Programmes : la liste égale le serveur", "op-prog", "direction", ordre=60)
def lire_liste(a):
    ouvrir(a, PROGRAMMES, "Programmes de", niveau=niveau())
    lu = liste()
    for p in lu["programmes"][:4]:
        montre(a, p["matiere"])
    for c in lu["classes"]:
        montre(a, c["nom"])
    a.verifie(lu["programmes"], "Aucun programme au niveau de la 7ème.")
    a.capture("cours-p1-liste")


@scenario("P2 Programmes : les chapitres écrits en v1 sont repris", "op-prog", "direction", ordre=61)
def lire_reprise(a):
    ouvrir_maths(a)
    for titre in ("Calcul littéral", "Équations du premier degré", "Inéquations"):
        montre(a, titre)
    montre(a, "Ajouté par")
    a.capture("cours-p2-programme")


@scenario("P3 Ajouter un chapitre", "op-prog", "direction", ecrit=True, ordre=62)
def ajouter(a):
    ouvrir_maths(a)
    a.toucher("Ajouter un chapitre")
    montre(a, "Nouveau chapitre")
    branche(a)
    a.taper(PROPORTIONS, champ=0)
    a.taper("Reconnaître une proportion\nLa règle de trois\nLes pourcentages", champ=1)
    a.capture("cours-p3-formulaire")
    a.toucher("Ajouter", -1)
    montre(a, "Chapitre ajouté au programme")
    attend_base(a, lambda: a.base("select c.origine || '|' || count(l.id) from programme_chapitre c join lecon l on l.chapitre_id = c.id "
                                  f"where c.titre = '{PROPORTIONS}' group by c.origine"), "ECOLE|3", "le chapitre en base")
    a.ne_voit_plus("Nouveau chapitre")
    montre(a, PROPORTIONS)


@scenario("P4 Modifier un chapitre : une leçon de plus", "op-prog", "direction", ecrit=True, ordre=63)
def modifier(a):
    avant = {l["titre"]: l["id"] for l in chapitre(PROPORTIONS)["lecons"]}
    ouvrir_maths(a, PROPORTIONS)
    a.toucher(PROPORTIONS)
    a.toucher("Modifier", -1)
    montre(a, "Modifier le chapitre")
    a.toucher("Ajouter une leçon")
    a.attendre(lambda: len(a.champs()) == 5, "le champ de la leçon neuve")
    a.taper("Les échelles", champ=4)
    a.toucher("Enregistrer", -1)
    montre(a, "Chapitre enregistré")
    apres = {l["titre"]: l["id"] for l in chapitre(PROPORTIONS)["lecons"]}
    a.verifie(list(apres) == [*avant, "Les échelles"] and all(apres[t] == i for t, i in avant.items()), f"Leçons : {apres}")


@scenario("P5 Changer l'ordre, avec un mot aux enseignants", "op-prog", "direction", ecrit=True, ordre=64)
def ordonner(a):
    code, corps = nouveau(SUITES, ["Suites simples"])
    a.verifie(code == 201, f"Second chapitre refusé : {code} {corps}")
    avant = [c["titre"] for c in programme()["chapitres"]]
    ouvrir_maths(a, SUITES)
    a.toucher("Changer l’ordre")
    montre(a, "Déplacez un chapitre")
    a.capture("cours-p5-ordre")
    monter(a, SUITES)
    montre(a, "1 chapitre déplacé")
    a.toucher("Enregistrer", -1)
    montre(a, "Enregistrer le nouvel ordre ?")
    a.taper("Les suites d'abord", champ=0)
    a.capture("cours-p5-relecture")
    a.toucher("Enregistrer", -1)
    montre(a, "Nouvel ordre enregistré")
    apres = [c["titre"] for c in programme()["chapitres"]]
    a.verifie(apres != avant and sorted(apres) == sorted(avant), f"Ordre inchangé : {apres}")
    attend_base(a, lambda: a.base(f"select message from programme_changement where programme_id = '{maths()}'"), "Les suites d'abord", "le mot en base")
    a.ne_voit_plus("Nouvel ordre enregistré")
    a.toucher("Ordre changé le")
    montre(a, "Changements d'ordre", "Les suites d'abord")


@scenario("P6 Un chapitre d'enseignant devient celui de l'école", "op-prog", "direction", ecrit=True, ordre=65)
def adopter(a):
    ouvrir_maths(a, "Inéquations")
    a.toucher("Inéquations")
    montre(a, "En faire un chapitre de l'école")
    a.toucher("En faire un chapitre de l’école")
    montre(a, "Toutes les classes du niveau le suivront")
    a.toucher("Confirmer", -1)
    attend_base(a, lambda: a.base(f"select origine from programme_chapitre where titre = 'Inéquations' and programme_id = '{maths()}'"), "ECOLE",
                "le chapitre adopté")
    a.verifie(len(chapitre("Inéquations")["exemplaires"]) >= 2, "La 7ème B ne suit pas le chapitre adopté.")


@scenario("P6b Un chapitre v1 sans période en reçoit une, malgré celui déjà commencé", "op-prog", "direction", ecrit=True, ordre=65)
def ranger_v1(a):
    """Les trois chapitres v1 sont sans période, et le premier est commencé."""
    # Le journal (S12) a pu commencer le deuxième : il est alors verrouillé, et c'est le troisième qu'on range.
    titre = "Inéquations" if chapitre("Équations du premier degré")["commenceEn"] else "Équations du premier degré"
    ouvrir_maths(a, titre, ordre=1)
    montre(a, "Déplacez un chapitre")
    monter(a, titre)
    montre(a, "1 chapitre déplacé")
    a.toucher("Enregistrer", -1)
    montre(a, "Enregistrer le nouvel ordre ?")
    a.toucher("Enregistrer", -1)
    montre(a, "Nouvel ordre enregistré")
    a.verifie(chapitre(titre)["sousPeriodeId"] == periode(4)["id"], f"{titre} n'a pas reçu la période 4.")
    # Le premier, commencé : adopté, puis rangé dans la période où il a été vu, même close.
    a.ne_voit_plus("Nouvel ordre enregistré")
    a.toucher("Calcul littéral")
    a.toucher("En faire un chapitre de l’école")
    a.toucher("Confirmer", -1)
    attend_base(a, lambda: a.base(f"select origine from programme_chapitre where titre = 'Calcul littéral' and programme_id = '{maths()}'"), "ECOLE",
                "le chapitre adopté")
    ouvrir_maths(a, "Calcul littéral")
    a.toucher("Calcul littéral")
    a.toucher("Modifier", -1)
    montre(a, "Modifier le chapitre")
    a.toucher("Période 1", -1)
    a.capture("cours-p6b-periode")
    a.toucher("Enregistrer", -1)
    montre(a, "Chapitre enregistré")
    a.verifie(chapitre("Calcul littéral")["sousPeriodeId"] == periode(1)["id"], "Calcul littéral n'a pas reçu la période 1.")


def mettre_de_cote(a, lecon, motif):
    code, corps = api("PUT", f"/sync/academics/lecon-suivis/{lecon['id']}/{cours()}", {
        "authorId": poste()["id"], "nonTraitee": True, "motif": motif, "clientUpdatedAt": outils().maintenant()})
    a.verifie(code in (200, 201), f"« Ne pas traiter » refusé : {code} {corps}")


@scenario("P7 Leçons non traitées : accepter, faire reprendre", "op-prog", "direction", ecrit=True, ordre=66)
def non_traitees(a):
    premiere, seconde = chapitre(PROPORTIONS)["lecons"][:2]
    mettre_de_cote(a, premiere, "Déjà vue en 6ème")
    mettre_de_cote(a, seconde, "Matériel absent")
    decision = lambda l: a.base(f"select coalesce(decision, '') || '|' || coalesce(decision_message, '') from lecon_suivi where lecon_id = '{l['id']}'")
    ouvrir(a, PROGRAMMES, "Leçons non traitées", niveau=niveau(), vue="untreated")
    montre(a, "Déjà vue en 6ème", "Matériel absent")
    a.capture("cours-p7-a-voir")
    rang = [t for t in lit(a) if "Déjà vue en 6ème" in t or "Matériel absent" in t]
    a.toucher("Accepter", 0 if "Déjà vue" in rang[0] else 1)
    attend_base(a, lambda: decision(premiere), "ACCEPTEE|", "le motif accepté")
    a.toucher("Faire reprendre")
    montre(a, "Faire reprendre cette leçon")
    a.taper("Le matériel est arrivé", champ=0)
    a.toucher("Envoyer", -1)
    attend_base(a, lambda: decision(seconde), "REPRISE_DEMANDEE|Le matériel est arrivé", "la reprise demandée")
    a.capture("cours-p7-deja-vues")


@scenario("P8 Un autre poste a changé le programme : on relit, rien ne s'écrase", "op-prog", "direction", ecrit=True, ordre=67)
def conflit(a):
    ouvrir_maths(a, SUITES)
    a.toucher(SUITES)
    a.toucher("Modifier", -1)
    montre(a, "Modifier le chapitre")
    code, corps = nouveau("Venu d'un autre poste", ["Une leçon"])
    a.verifie(code == 201, f"L'autre poste est refusé : {code} {corps}")
    a.taper("Suites modifiées", champ=0)
    a.toucher("Enregistrer", -1)
    montre(a, "Le programme a changé entre-temps", "Venu d'un autre poste")
    a.verifie(chapitre("Suites modifiées") is None and chapitre(SUITES) is not None, "Le titre a été écrasé.")


@scenario("P9 Supprimer un chapitre neuf ; celui qui sert est refusé", "op-prog", "direction", ecrit=True, ordre=68)
def supprimer(a):
    ouvrir_maths(a, SUITES)
    a.toucher(SUITES)
    a.toucher("Modifier", -1)
    a.toucher("Supprimer ce chapitre")
    montre(a, f"Supprimer « {SUITES} » ?")
    a.toucher("Supprimer", -1)
    montre(a, "Chapitre supprimé")
    a.verifie(chapitre(SUITES) is None, "Le chapitre est resté.")
    # Une leçon laissée de côté tient à son chapitre.
    ouvrir_maths(a, PROPORTIONS)
    a.toucher(PROPORTIONS)
    a.toucher("Modifier", -1)
    montre(a, "Modifier le chapitre")
    a.capture("cours-p9-chapitre-utilise")
    a.toucher("Supprimer ce chapitre")
    a.toucher("Supprimer", -1)
    montre(a, "il ne peut plus être supprimé")
    a.verifie(chapitre(PROPORTIONS) is not None, "Un chapitre utilisé a été supprimé.")


@scenario("P10 Hors connexion : l'écran le dit et ne perd rien", "op-prog", "direction", ecrit=True, ordre=69)
def hors_ligne(a):
    ouvrir_maths(a, PROPORTIONS)
    a.toucher("Ajouter un chapitre")
    branche(a)
    a.taper("Écrit hors ligne", champ=0)
    a.taper("Une leçon", champ=1)
    couper_reseau(a)
    try:
        a.toucher("Ajouter", -1)
        montre(a, "Pas de connexion. Rien n'a été enregistré")
        a.verifie(chapitre("Écrit hors ligne") is None, "Le chapitre est parti sans réseau.")
    finally:
        rendre_reseau(a)
    a.toucher("Ajouter", -1)
    montre(a, "Chapitre ajouté au programme")
    a.verifie(chapitre("Écrit hors ligne") is not None, "Le second envoi n'est pas arrivé.")


@scenario("P11 L'enseignant n'a pas le menu", "op-prog", "enseignant", ordre=70)
def sans_droit(a):
    a.fermer()
    a.aller("/home")
    cache(a, "Orga pédagogique")
    code, _ = api("GET", f"/academics/programmes/{maths()}")
    a.verifie(code == 403, f"Le serveur laisse lire l'enseignant : {code}")
