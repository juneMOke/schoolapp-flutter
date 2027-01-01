"""Les quatre pages Dépenses : elles s'ouvrent sur les trois formats, et
chaque vue de maquette est prise au format de la maquette."""
import re
import time

from scenarios import scenario

REGISTRE = "/home/depenses-frais-fonctionnement"
VALIDATIONS = "/home/depenses-validations"
SALAIRES = "/home/depenses-salaires"
TABLEAU = "/home/depenses-tableau-de-bord?periode=year"

PAGES = {
    "depenses-registre": ("Registre", REGISTRE, {"periode": "year"}),
    "depenses-validations": ("Validations", VALIDATIONS, {}),
    "depenses-viser": ("Validations ▸ À viser", VALIDATIONS, {"onglet": "visa"}),
    "depenses-salaires": ("Dépenses salariales", SALAIRES, {}),
    "depenses-decaissements": ("Dépenses salariales ▸ Décaissements", SALAIRES, {"onglet": "flows"}),
    "depenses-avances": ("Dépenses salariales ▸ Avances", SALAIRES, {"onglet": "advances"}),
    "depenses-tableau": ("Tableau de bord", TABLEAU, {}),
}


def pret(a):
    """Une installation neuve reçoit ses dépenses à la première synchronisation."""
    a.format("poste")
    a.voit("À jour", 120)
    # Le voyant peut dire « À jour » avant que les dépenses soient arrivées.
    a.aller(REGISTRE, periode="year")
    a.voit(re.compile(r"^\d+ lignes"), 120)


def _page(cle, titre, adresse, question, compte):
    def ouvre(a):
        pret(a)
        for format in ("poste", "tablette", "telephone"):
            a.format(format)
            a.aller(adresse, **question)
            time.sleep(1)
            a.capture(f"{cle}-{compte}-{format}")
            a.ne_voit_pas(r"n.a pas pu répondre|Page Not Found|Une erreur|Accès refusé")
            a.aucune_erreur()
    ouvre.__name__ = cle
    scenario(f"{titre}, sur les trois formats", cle, compte)(ouvre)


for _cle, (_titre, _adresse, _question) in PAGES.items():
    for _compte in ("caisse", "direction"):
        if _cle == "depenses-tableau" and _compte == "caisse":
            continue  # lecture : direction seulement
        _page(_cle, _titre, _adresse, _question, _compte)


VUES = {}


def montrer(a, nom):
    """Ouvre une vue de maquette et en prend la capture."""
    image, adresse, question, avant = VUES[nom]
    a.fermer()
    a.format("poste")
    a.aller("/home")
    time.sleep(0.4)
    # Les maquettes de 1280 ont le menu réduit, les plus larges l'ouvrent.
    a.menu(deplie=image not in MENU_REDUIT)
    a.aller(adresse, **question)
    time.sleep(0.8)
    a.charge()
    if avant:
        avant(a)
    a.maquette(nom, image)


def _vues(cle, titre, liste, compte="direction", ordre=40):
    VUES.update({nom: tuple(reste) for nom, *reste in liste})

    def compare(a):
        pret(a)
        for nom, *_ in liste:
            montrer(a, nom)
    compare.__name__ = f"maquettes_{cle}"
    scenario(f"{titre} contre ses maquettes", f"maquette-{cle}", compte, ordre=ordre)(compare)


def touche(*textes):
    def f(a):
        a.format((1280, 1400))
        for t in textes:
            a.toucher(t)
            time.sleep(0.6)
    return f


MENU_REDUIT = {f"{m}/{n:02}" for m, ns in {
    "Registre": (9, 13, 21, 27, 28, 36, 38, 40), "Validations": (11, 25),
    "Salariales": (11, 15, 33, 37), "Tableau-Bord": (8,)}.items() for n in ns}
AN, MOIS = {"periode": "year"}, {"periode": "month"}
_vues("registre", "Registre", [
    ("reg-an-1280", "Registre/13", REGISTRE, AN, None),
    ("reg-mois-1280", "Registre/09", REGISTRE, MOIS, None),
    ("reg-mois-1440", "Registre/11", REGISTRE, MOIS, None),
    ("reg-mois-1920", "Registre/12", REGISTRE, MOIS, None),
    ("reg-mois-960", "Registre/08", REGISTRE, MOIS, None),
    ("reg-mois-800", "Registre/06", REGISTRE, MOIS, None),
    ("reg-mois-740", "Registre/04", REGISTRE, MOIS, None),
    ("reg-mois-600", "Registre/05", REGISTRE, MOIS, None),
    ("reg-mois-360", "Registre/01", REGISTRE, MOIS, None),
    ("reg-aucun", "Registre/21", REGISTRE, {**AN, "q": "zzzz"}, None),
    ("reg-form", "Registre/27", REGISTRE, MOIS, touche("Nouvelle dépense")),
    ("reg-declare", "Registre/28", REGISTRE, MOIS, touche("Nouvelle dépense", "Déjà payée")),
    ("reg-form-360", "Registre/34", REGISTRE, MOIS, touche("Nouvelle dépense")),
    ("reg-fiche-attente", "Registre/36", REGISTRE, {**AN, "q": "Mwamba"}, touche("Avance sur salaire — Mwamba Ilunga Clarisse")),
    ("reg-fiche-approuvee", "Registre/38", REGISTRE, {**AN, "q": "Kiala"}, touche("Prêt au personnel · 3 mois — Kiala Mvuemba Hervé")),
    ("reg-fiche-viser", "Registre/40", REGISTRE, {**AN, "q": "Facture SNEL", "visa": "toVisa"}, touche("Facture SNEL")),
])
_vues("validations", "Validations", [
    ("val-1280", "Validations/11", VALIDATIONS, {}, None),
    ("val-1440", "Validations/13", VALIDATIONS, {}, None),
    ("val-1920", "Validations/14", VALIDATIONS, {}, None),
    ("val-960", "Validations/10", VALIDATIONS, {}, None),
    ("val-800", "Validations/07", VALIDATIONS, {}, None),
    ("val-740", "Validations/05", VALIDATIONS, {}, None),
    ("val-600", "Validations/06", VALIDATIONS, {}, None),
    ("val-360", "Validations/01", VALIDATIONS, {}, None),
    ("vis-1280", "Validations/25", VALIDATIONS, {"onglet": "visa"}, None),
    ("vis-800", "Validations/08", VALIDATIONS, {"onglet": "visa"}, None),
])
_vues("salaires", "Dépenses salariales", [
    ("sal-1280", "Salariales/11", SALAIRES, {}, None),
    ("sal-1440", "Salariales/13", SALAIRES, {}, None),
    ("sal-1920", "Salariales/14", SALAIRES, {}, None),
    ("sal-960", "Salariales/10", SALAIRES, {}, None),
    ("sal-800", "Salariales/07", SALAIRES, {}, None),
    ("sal-600", "Salariales/06", SALAIRES, {}, None),
    ("sal-360", "Salariales/01", SALAIRES, {}, None),
    ("sal-flux-1280", "Salariales/33", SALAIRES, {"onglet": "flows", "periode": "month"}, None),
    ("sal-avances-1280", "Salariales/37", SALAIRES, {"onglet": "advances"}, None),
    ("sal-ordre", "Salariales/15", SALAIRES, {}, lambda a: (a.format((1280, 1019)), a.toucher("Décaisser"))),
    ("sal-ordre-360", "Salariales/23", SALAIRES, {}, lambda a: (a.format((1280, 1019)), a.toucher("Décaisser"))),
])
_vues("tableau", "Tableau de bord", [
    ("tdb-1280", "Tableau-Bord/08", TABLEAU, {}, None),
    ("tdb-1440", "Tableau-Bord/09", TABLEAU, {}, None),
    ("tdb-1920", "Tableau-Bord/10", TABLEAU, {}, None),
    ("tdb-960", "Tableau-Bord/07", TABLEAU, {}, None),
    ("tdb-800", "Tableau-Bord/05", TABLEAU, {}, None),
    ("tdb-600", "Tableau-Bord/04", TABLEAU, {}, None),
    ("tdb-360", "Tableau-Bord/01", TABLEAU, {}, None),
])
