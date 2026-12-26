"""Les gestes de la caisse et du stock : chacun est relu dans la base."""
import time

from scenarios import scenario

PLUS = "\ue047"  # l'icône « + », lue comme un texte


def _vente(a, depuis):
    """La vente arrivée au serveur après `depuis` : (id, encaissements, monnaie)."""
    def lue():
        return a.base(
            "select s.id || '|' || string_agg(t.amount_in_cents || ' ' || t.currency, '+' order by t.currency) "
            "|| '|' || coalesce(s.change_given_in_cents || ' ' || s.change_given_currency, '-') "
            "from boutique_sales s join boutique_sale_tenders t on t.sale_id = s.id "
            f"where s.created_at > '{depuis}' group by s.id")
    return a.attendre(lue, "la vente dans la base", 60).split("|")


def _stock(a, article, colonne="on_hand"):
    return int(a.base(
        f"select l.{colonne} from boutique_stock_levels l join boutique_articles b on b.product_id = l.product_id "
        f"where b.label = '{article}' and b.active and l.size is null"))


def _ajoute(a, article, quantite=1):
    """Un panier d'un seul article, à prix unique."""
    a.format("poste")
    # Le taux et le stock arrivent avec la synchronisation : sur une
    # installation neuve, la première dure une trentaine de secondes.
    a.voit("À jour", 120)
    a.aller("/home/boutique-achats")
    a.voit("Panier")
    if "Vider" in a.textes():  # un parcours interrompu a laissé son panier
        a.toucher("Vider")
        a.toucher("Vider", n=-1)
    a.voit("Touchez un article")
    a.toucher(article)
    for _ in range(quantite - 1):
        a.toucher(PLUS, n=-1)
    a.toucher(f"Ajouter {quantite} au panier")
    a.voit(f"Panier · {quantite} article")


def _encaisse(a, puis="Nouvelle vente"):
    debut = a.base("select now()")
    a.toucher("Encaisser ", n=-1)
    a.voit("Vente encaissée")
    a.aucune_erreur()
    vente = _vente(a, debut)
    # La confirmation couvre la fenêtre un instant, avec le même titre.
    a.attendre(lambda: sum("Vente encaissée" in t for t in a.textes()) == 1, "la fin de la confirmation")
    time.sleep(0.5)
    a.toucher(puis)
    a.ne_voit_plus("Vente encaissée")
    return vente


def _numero(a, vente):
    """Le numéro du reçu, tel que le journal l'affiche."""
    return a.attendre(lambda: a.base(
        "select right(d.document_number, 6) from boutique_sales s join editique_documents d "
        f"on d.id = s.receipt_document_id where s.id = '{vente}'"), "le numéro du reçu")


def _carte(a, article):
    """La page du stock, réduite à la carte d'un article."""
    a.format("poste")
    a.aller("/home/bq-stock")
    a.voit("Toutes les familles")
    a.taper(article, champ=0)
    a.ne_voit_plus("Polo Lacoste")


def _fenetre_fermee(a):
    """Le geste confirmé, la fenêtre se referme seule : changer de page avant
    fermerait la page à sa place."""
    a.ne_voit_plus("Annuler")
    time.sleep(0.5)


def _ferme_la_fiche(a):
    """La fiche d'une vente reste ouverte après le geste : le parcours suivant
    ne doit pas commencer dessous."""
    time.sleep(2.5)  # la confirmation couvre la fiche, puis s'efface
    if "Reçu A4" in a.textes():
        a.ordre("pop")
    a.ne_voit_plus("Reçu A4")
    a.aucune_erreur()


def _recoit(a, article, quantite):
    avant = _stock(a, article)
    _carte(a, article)
    a.toucher("Réception", n=-1)
    a.voit("Enregistrer")
    time.sleep(1)  # la fenêtre finit de s'ouvrir
    a.taper(str(quantite), champ=1)
    a.toucher("Papeterie du Centre")
    a.toucher(f"Enregistrer +{quantite}")
    a.attendre(lambda: _stock(a, article) == avant + quantite, f"{quantite} « {article} » en plus")
    _fenetre_fermee(a)


@scenario("une vente en dollars sort l'article du stock", "boutique-vente", "caisse", ecrit=True, ordre=60)
def vendre(a):
    avant = _stock(a, "Écusson brodé")
    _ajoute(a, "Écusson brodé")
    a.taper("20", champ=1)
    a.voit("Monnaie à rendre")
    _, percu, monnaie = _encaisse(a)
    a.verifie((percu, monnaie) == ("1000 USD", "-"), f"Encaissement inattendu : {percu}, monnaie {monnaie}")
    a.verifie(_stock(a, "Écusson brodé") == avant - 1, "Le stock n'a pas baissé d'un article.")


@scenario("un prix en francs payé en dollars rend des francs", "boutique-vente", "caisse", ecrit=True, ordre=61)
def rendre_des_francs(a):
    _ajoute(a, "Badge de l’école")
    a.toucher("Dollars")
    a.voit("Encaisser 6")
    _, percu, monnaie = _encaisse(a)
    a.verifie(percu == "600 USD" and monnaie.endswith(" CDF"), f"Attendu 6 $ et des francs rendus : {percu}, {monnaie}")


@scenario("la Direction annule une vente du jour", "boutique-journal", "direction", ecrit=True, ordre=70)
def annuler(a):
    avant = _stock(a, "Carnet de liaison")
    _ajoute(a, "Carnet de liaison")
    vente, *_ = _encaisse(a, puis="Voir au journal")
    a.toucher(_numero(a, vente))
    a.toucher("Annuler la vente")
    a.toucher("Doublon", n=-1)
    a.toucher("Confirmer l’annulation")
    a.attendre(lambda: a.base(f"select cancellation_reason from boutique_sales where id = '{vente}'") == "DUPLICATE",
               "l'annulation dans la base")
    a.attendre(lambda: _stock(a, "Carnet de liaison") == avant, "le retour en stock")
    _ferme_la_fiche(a)


@scenario("une réception fait monter le stock", "boutique-stock", "direction", ecrit=True, ordre=71)
def recevoir(a):
    _recoit(a, "Carnet de liaison", 4)
    a.aucune_erreur()


@scenario("un inventaire avec écart demande un motif et corrige le stock", "boutique-stock", "direction", ecrit=True, ordre=72)
def inventorier(a):
    avant = _stock(a, "Carnet de liaison")
    debut = a.base("select now()")
    _carte(a, "Carnet de liaison")
    a.toucher("Compter", n=-1)
    a.voit("Valider le comptage")
    time.sleep(1)
    a.taper(str(avant - 2), champ=1)
    a.voit("Motif de l'écart")
    a.toucher("Perte ou vol")
    a.toucher("Valider le comptage")
    a.attendre(lambda: a.base(
        "select g.reason_code || ' ' || m.expected || ' ' || m.counted from boutique_stock_gestures g "
        "join boutique_stock_movements m on m.gesture_id = g.id "
        f"where g.kind = 'INVENTORY' and g.created_at > '{debut}'") == f"LOST_OR_STOLEN {avant} {avant - 2}",
        "l'inventaire et son motif dans la base")
    a.verifie(_stock(a, "Carnet de liaison") == avant - 2, "Le stock n'est pas égal au compté.")
    _fenetre_fermee(a)
    a.aucune_erreur()


@scenario("un article payé en rupture est réservé, puis remis au réassort", "boutique-journal", "direction", ecrit=True, ordre=73)
def remettre(a):
    article = "Cravate de l’école"
    reserve = _stock(a, article, "reserved")
    _ajoute(a, article, max(_stock(a, article) - reserve, 0) + 1)
    vente, *_ = _encaisse(a)
    ligne = f"select quantity - delivered_quantity from boutique_sale_lines where sale_id = '{vente}'"
    a.verifie(a.base(ligne) == "1", "La vente ne laisse pas un article à remettre.")
    a.verifie(_stock(a, article, "reserved") == reserve + 1, "L'article payé n'est pas réservé.")
    _recoit(a, article, 5)
    a.aller("/home/boutique-tableau-de-bord", onglet="journal", periode="aujourdhui")
    a.toucher(_numero(a, vente))
    a.toucher("Remettre", n=-1)
    a.attendre(lambda: a.base(ligne) == "0", "la remise dans la base")
    a.verifie(a.base(f"select sum(quantity) from boutique_sale_deliveries where sale_id = '{vente}'") == "1",
              "La remise n'a pas sa ligne.")
    a.verifie(_stock(a, article, "reserved") == reserve, "La réservation n'est pas levée.")
    _ferme_la_fiche(a)


@scenario("un nouveau prix ne touche pas les ventes déjà faites", "boutique-stock", "direction", ecrit=True, ordre=74)
def changer_un_prix(a):
    article = "Cravate de l’école"
    prix = "select unit_price_in_cents from boutique_sale_lines where sale_id = '{}'"
    _ajoute(a, article)
    ancienne, *_ = _encaisse(a)
    avant = int(a.base(prix.format(ancienne)))
    neuf, debut = avant + 100, a.base("select now()")
    _carte(a, article)
    a.toucher(article, n=-1)
    a.toucher("Modifier", n=-1)
    a.voit(f"Modifier · {article}")
    time.sleep(1)
    a.taper(str(neuf // 100), champ=3)
    a.voit("Le nouveau prix vaut pour les prochaines ventes")
    a.toucher("Enregistrer", n=-1)
    a.attendre(lambda: a.base(
        "select old_price_in_cents || ' ' || new_price_in_cents from boutique_article_changes "
        f"where new_price_in_cents is not null and created_at > '{debut}'") == f"{avant} {neuf}",
        "l'ancien et le nouveau prix dans la base")
    _fenetre_fermee(a)
    _ajoute(a, article)
    suivante, *_ = _encaisse(a)
    a.verifie(int(a.base(prix.format(suivante))) == neuf, "La vente suivante n'a pas le nouveau prix.")
    a.verifie(int(a.base(prix.format(ancienne))) == avant, "L'ancienne vente a changé de prix.")
    a.aucune_erreur()
