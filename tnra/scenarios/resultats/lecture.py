"""Les six pages Résultats : elles s'ouvrent, disent juste, tiennent partout."""
import re
import time

from scenarios import scenario

PAGES = {
    "saisie": ("Saisie des notes", {}),
    "tableau": ("Tableau de bord", {}),
    "statistiques": ("Tableau de bord ▸ Statistiques", {"vue": "statistiques"}),
    "cloture": ("Tableau de bord ▸ Clôture", {"vue": "cloture"}),
    "classe": ("Résultats par classe", {}),
    "palmares": ("Palmarès", {}),
    "bulletins": ("Bulletins", {}),
    "documents": ("Documents", {}),
}


@scenario("première connexion : la première classe s'ouvre seule", "saisie", "mixte", ordre=1)
def premiere_connexion(a):
    # Sur une installation neuve, les classes n'arrivent qu'avec la synchro.
    a.aller("saisie")
    a.attendre(lambda: "eleve=" in a.adresse(), "une classe ouverte d'office", 120)
    a.voit(re.compile(r"^Classe "))
    a.ne_voit_pas("Aucune classe ouverte")


def _page(cle, titre, question, ecole):
    def ouvre(a):
        page = "tableau" if cle in ("statistiques", "cloture") else cle
        for format in ("poste", "tablette", "telephone"):
            a.format(format)
            a.aller(page, **question)
            time.sleep(1)  # la page neuve remplace l'ancienne
            a.capture(f"{cle}-{ecole}-{format}")
            a.ne_voit_pas(r"n.a pas pu répondre|Page Not Found|Une erreur")
            if ecole == "etapes":
                a.ne_voit_pas(r"p[ée]riode")
            a.aucune_erreur()
    ouvre.__name__ = cle  # avant l'inscription : le nom fait la clé du scénario
    scenario(f"{titre}, sur les trois formats", cle, ecole)(ouvre)


for _cle, (_titre, _question) in PAGES.items():
    for _ecole in ("etapes", "mixte"):
        _page(_cle, _titre, _question, _ecole)


TABLEAU = "academics/tableau-de-bord"


@scenario("l'école aux rythmes mêlés s'ouvre en un seul appel", "tableau", "mixte", ordre=40)
def un_seul_appel(a):
    avant = len(a.appels(TABLEAU))
    a.aller("classe")
    a.charge()
    a.aller("tableau")
    a.voit("Tableau de bord")
    a.charge()
    codes = [c for c, _ in a.appels(TABLEAU, avant)]
    a.verifie(codes and 422 not in codes, f"Réponses du serveur : {codes}. Un 422 fait redemander la page.")


@scenario("la dernière copie s'affiche sans attendre le serveur", "tableau", "etapes", ordre=40)
def copie_d_abord(a):
    a.aller("tableau")
    a.charge()
    a.aller("classe")
    a.charge()
    a.aller("tableau")
    a.voit("mise à jour en cours")
    a.voit("Taux de réussite", 1)  # les chiffres sont déjà là
    a.charge()
    a.ne_voit_pas("mise à jour en cours|Hors ligne")


def _apercu(ecole):
    def apercu(a):
        a.format("poste")
        a.aller("documents")
        a.voit("Documents à imprimer")
        a.attendre(lambda: any(re.search(r"^Générer \d+ page", t) for t in a.textes()),
                   "le nombre de pages de l'aperçu", 30)
        a.capture(f"apercu-{ecole}-poste")
    scenario("l'aperçu dit combien de pages sortiront", "documents", ecole, ordre=45)(apercu)


for _ecole in ("etapes", "mixte"):
    _apercu(_ecole)
