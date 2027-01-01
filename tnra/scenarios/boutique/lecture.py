"""Les trois pages Boutique : elles s'ouvrent et tiennent sur les trois formats."""
import time

from scenarios import scenario

PAGES = {
    "boutique-tableau": ("Tableau de bord", "boutique-tableau-de-bord", {"periode": "annee"}),
    "boutique-journal": ("Journal des ventes", "boutique-tableau-de-bord", {"onglet": "journal", "periode": "annee"}),
    "boutique-vente": ("Point de vente", "boutique-achats", {}),
    "boutique-stock": ("Articles et stock", "bq-stock", {}),
    "boutique-stock-liste": ("Articles et stock ▸ liste", "bq-stock", {"affichage": "liste"}),
}


def _page(cle, titre, menu, question, compte):
    def ouvre(a):
        # Une installation neuve reçoit le stock avec sa première
        # synchronisation : photographiée avant, la page serait vide.
        a.format("poste")
        a.voit("À jour", 120)
        for format in ("poste", "tablette", "telephone"):
            a.format(format)
            a.aller(f"/home/{menu}", **question)
            time.sleep(1)  # la page neuve remplace l'ancienne
            a.capture(f"{cle}-{compte}-{format}")
            a.ne_voit_pas(r"n.a pas pu répondre|Page Not Found|Une erreur|Accès refusé")
            a.aucune_erreur()
    ouvre.__name__ = cle
    scenario(f"{titre}, sur les trois formats", cle, compte)(ouvre)


for _cle, (_titre, _menu, _question) in PAGES.items():
    for _compte in ("caisse", "direction"):
        _page(_cle, _titre, _menu, _question, _compte)
