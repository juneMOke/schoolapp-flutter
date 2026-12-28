"""Le Tableau de bord des classes (TB1 à TB16), école T."""
import re

from scenarios.classes.gestes import (LISTES, REPARTITION, TABLEAU, base, cache, hors_ligne, jeu, lire, lit, montre, ouvrir,
                                      scenario, totaux, annee)

PAGE, QUI = "classes-tableau", "tableau"


def _tableau(a, **question):
    base(a)
    ouvrir(a, TABLEAU, "Tableau de bord des classes", **question)


def _tuiles(a, email, an="2026-2027"):
    n, actifs, f, g, inactifs = totaux(email, an)
    montre(a, str(actifs), str(f), str(g), str(inactifs), f"Total · {n} classes", "1 élève" if actifs == 1 else f"{actifs} élèves", f"{f} F", f"{g} G")


@scenario("tuiles, cycles, graphique et total disent la même chose (TB1, TB3)", PAGE, QUI, ordre=10)
def tb1(a):
    _tableau(a)
    _tuiles(a, jeu().TABLEAU)
    montre(a, "+27 vs l'an dernier", "56 % des actifs", "44 % des actifs", "dans 4 cycles", "moyenne 23,0")
    for total, inactifs in ((42, "1 inactif"), (138, "4 inactifs"), (57, "3 inactifs"), (87, "5 inactifs")):
        montre(a, re.compile(rf"^{total}$"), inactifs)
    a.capture("classes-tableau")


@scenario("un cycle à la fois ; ses liens règlent la page (TB4)", PAGE, QUI, ordre=12)
def tb4(a):
    _tableau(a)
    a.toucher("3 classes · 13 % des élèves")
    montre(a, "Filtrer le tableau sur ce cycle")
    a.toucher("Filtrer le tableau sur ce cycle")
    montre(a, "Total · 3 classes", "42 élèves")
    a.toucher("Voir le graphique des niveaux")
    montre(a, "moyenne 14,0")
    a.toucher("6 classes · 43 % des élèves")
    a.attendre(lambda: sum("Filtrer le tableau" in t for t in lit(a)) == 1, "un seul cycle déplié")


@scenario("tri, filtre, recherche et total du filtre (TB6)", PAGE, QUI, ordre=13)
def tb6(a):
    _tableau(a)
    for mot, attendu in (("ngalula", "Total · "), ("cteb7a", "Total · 1 classe")):
        a.taper(mot, champ=0)
        montre(a, attendu)
    montre(a, "34 élèves", "22 F", "12 G")
    a.taper("zzz", champ=0)
    montre(a, "Aucune classe ne correspond à la recherche.")
    a.taper("", champ=0)
    a.toucher("MAT")
    montre(a, "Total · 3 classes", "42 élèves")


@scenario("la fenêtre d'une classe : actifs, inactifs, motif et date (TB7)", PAGE, QUI, ordre=14)
def tb7(a):
    _tableau(a)
    a.taper("cteb7a", champ=0)
    montre(a, "Total · 1 classe")
    a.toucher("7ème (CTEB) A", -1)
    montre(a, "65 % de filles", "M. Ilunga Banza", "NGALULA LUKUSA Judith")
    a.toucher("Inactifs", -1)
    montre(a, "MBAYA TSHIBANDA Abigaël", "TSHIBOLA MPUTU Christian", re.compile(r"depuis le 14 déc"))
    a.toucher("Listes d'élèves" if "Listes d'élèves" in a.textes() else "Listes d’élèves", -1)
    a.attendre(lambda: LISTES in a.adresse() and "class=" in a.adresse(), "la liste de la classe")
    montre(a, "7ème (CTEB) A", "NGALULA LUKUSA Judith")


@scenario("la fenêtre des inactifs, par motif (TB8)", PAGE, QUI, ordre=15)
def tb8(a):
    _tableau(a)
    a.toucher("voir les élèves")
    montre(a, "13 élèves inactifs", re.compile(r"Transfert.* · 6"))
    a.toucher(next(t for t in a.textes() if re.search(r"Transfert.* · 6", t)))
    montre(a, "NGOYI NTUMBA Divine")
    cache(a, "LUBOYA MWAMBA Emmanuel")


@scenario("l'année clôturée change tout l'écran, avec ses motifs (TB10, TB14)", PAGE, QUI, ordre=16)
def tb10(a):
    base(a)
    ouvrir(a, TABLEAU, "Tableau de bord des classes", annee=annee(jeu().TABLEAU, "2025-2026"))
    _tuiles(a, jeu().TABLEAU, "2025-2026")
    montre(a, "année clôturée")
    cache(a, "vs l'an dernier")
    a.verifie(not any("À jour ·" in l[4] and l[1] > 80 for l in a.lignes()), "Une année clôturée n'est pas « à jour ».")
    a.toucher("voir les élèves")
    montre(a, "21 élèves inactifs")
    a.ne_voit_plus("Motif non connu")


@scenario("hors ligne : mêmes nombres, année passée gardée (TB11)", PAGE, QUI, ordre=17)
def tb11(a):
    base(a)
    passee = annee(jeu().TABLEAU, "2025-2026")
    ouvrir(a, TABLEAU, "Tableau de bord des classes", annee=passee)
    montre(a, "année clôturée")
    hors_ligne(a)
    try:
        ouvrir(a, TABLEAU, "Tableau de bord des classes")
        _tuiles(a, jeu().TABLEAU)
        ouvrir(a, TABLEAU, "année clôturée", annee=passee)
        _tuiles(a, jeu().TABLEAU, "2025-2026")
        montre(a, "Copie du")
    finally:
        a.relais.retablir()


@scenario("école sans classe (TB15)", PAGE, "vide", ordre=60)
def tb15(a):
    ouvrir(a, TABLEAU, "Aucune classe pour cette année")
    ouvrir(a, REPARTITION, "Aucun niveau à répartir")
    ouvrir(a, LISTES, "Aucune classe pour l'instant")


@scenario("sans année passée, rien à comparer (TB3, TB16)", PAGE, "temoin", ordre=61)
def tb16(a):
    base(a)
    ouvrir(a, TABLEAU, "Tableau de bord des classes")
    _tuiles(a, jeu().TEMOIN)
    cache(a, "vs l'an dernier")
    a.verifie(not lire(f"select 1 from classroom_members m join app_user u on u.school_id = m.school_id where u.email = '{jeu().TEMOIN}' "
                       "and m.status = 'INACTIVE'"), "Le témoin n'a pas d'inactif.")
