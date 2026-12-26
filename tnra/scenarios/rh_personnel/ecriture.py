"""RH · Personnel : ce qui s'écrit (FP4 à FP6, AG2 à AG18, DR1, DR2).

Chaque geste est relu dans la base. `ordre` suit le catalogue ; les scénarios
partagent la base, donc chacun a ses agents à lui."""
import hashlib
import re
from datetime import date, timedelta

from scenarios import scenario
from scenarios.rh_personnel.gestes import (
    AUJOURDHUI, ENVOI_CONTRAT, ENVOI_CORRECTION, ENVOI_FICHE, ENVOI_PIECE, FICHIER, arrivee, cherche, choisir, compte,
    contrat, creer, dater, direction, ecole, enregistrer, etape_adresse, etape_identite, etape_poste, fiche, fiche_id,
    jeu, jour, maintenant, modifier, nouvelle, ouvrir, periodes, second_poste_contrat, second_poste_fiche)

ENTREE = date(AUJOURDHUI.year if AUJOURDHUI.month >= 9 else AUJOURDHUI.year - 1, 9, 7)
POSTE, PIECES = "Poste & contrat", "Diplômes & pièces"


def _agent(cle):
    return jeu().fixe(cle)


def _pret(a):
    """Synchronisé, lu sur le Fichier : la fiche d'un agent ne le dit pas."""
    a.aller(FICHIER)
    # « Partiellement à jour » aussi : après une coupure, un autre module
    # attend son prochain tirage.
    a.voit(re.compile("À jour|Partiellement à jour"), 120)


def _compteur(a):
    return int(a.base(f"select current_value from staff_sequences where school_id = {ecole()}"))


# ── Fichier ──
@scenario("créé hors ligne, l'agent part une seule fois au retour du réseau", "rh-fichier", "direction", ecrit=True, ordre=10)
def fp4(a):
    noms = ("Kiala", "Mvuemba", "Hervé")
    _pret(a)
    a.relais.couper()
    creer(a, noms, "997145508", "Enseignant", "Enseignant de cours", ENTREE, "Anglais",
          sorte="Vacataire / Prestataire", montant="5")
    a.verifie(fiche(a, *noms[:2]) is None, "La fiche est partie sans réseau.")
    cherche(a, "Kiala")
    a.voit("Sur la tablette")
    a.voit(re.compile("PROV-AG-"))
    a.relais.retablir()
    f = arrivee(a, noms)
    a.verifie(f["staff_number"] == "ETL-AG-0027", f"Matricule inattendu : {f['staff_number']}")
    p = a.attendre(lambda: periodes(a, f["id"]), "le contrat dans la base")
    a.verifie(len(p) == 1 and p[0]["amount_in_cents"] == 500 and p[0]["pay_mode"] == "HEURES_PRESTEES", f"Contrat : {p}")
    cherche(a, "Kiala")
    a.voit("ETL-AG-0027")
    # TB1, après la saisie : le nombre de nouveaux n'est pas écrit en dur.
    a.aller("/home/rh-personnel-tableau-de-bord")
    a.voit(re.compile(r"^14 agents · année"))
    a.voit("1 nouveau cette année")


@scenario("réponse perdue après l'écriture : rejouer ne double rien", "rh-fichier", "direction", ecrit=True, ordre=11)
def fp5(a):
    noms = ("Perdu", "Retour", "Alain")
    _pret(a)
    avant = _compteur(a)
    a.relais.perdre_reponse(ENVOI_FICHE)
    creer(a, noms, "810000105", "Administratif", "Comptable", ENTREE, sorte="Permanent", montant="300")
    f = arrivee(a, noms)
    a.attendre(lambda: len(a.relais.appels(ENVOI_FICHE)) > 1 and a.relais.appels(ENVOI_FICHE)[-1][3] in (200, 201),
               "le rejeu accepté", 120)
    a.attendre(lambda: len(periodes(a, f["id"])) == 1, "le contrat dans la base", 120)
    a.verifie(fiche(a, *noms[:2])["id"] == f["id"], "La fiche a changé d'identifiant.")
    a.verifie(_compteur(a) == avant + 1, f"Le compteur passe de {avant} à {_compteur(a)}.")


@scenario("une panne passagère se rattrape toute seule", "rh-fichier", "direction", ecrit=True, ordre=12)
def fp6a(a):
    noms = ("Panne", "Courte", "Alice")
    _pret(a)
    a.relais.repondre(503, ENVOI_FICHE)
    creer(a, noms, "810000106", "Appui", "Huissier", ENTREE, sorte="Permanent", montant="150")
    f = arrivee(a, noms, 150)
    a.attendre(lambda: len(periodes(a, f["id"])) == 1, "le contrat dans la base", 120)


@scenario("deux contrats au même jour : le refus se voit, se corrige, repart", "rh-fichier", "direction", ecrit=True, ordre=13)
def fp6b(a):
    agent = _agent("mwamba")
    _pret(a)
    a.relais.couper()
    modifier(a, agent, POSTE)
    a.taper("275", champ=2)
    enregistrer(a)
    second_poste_contrat(agent, AUJOURDHUI, jeu().permanent(290))
    a.relais.retablir()
    a.attendre(lambda: any(v[3] == 422 for v in a.relais.appels(ENVOI_CONTRAT)), "le refus du serveur", 120)
    cherche(a, "Mwamba")
    a.voit("Échec d'envoi", 60)
    avant = len(a.relais.appels(ENVOI_CONTRAT))
    a.toucher("Réessayer")
    a.attendre(lambda: len(a.relais.appels(ENVOI_CONTRAT)) > avant, "le second envoi")
    a.voit("Échec d'envoi", 60)
    vivantes = [p for p in periodes(a, agent) if p["effective_from"] == str(AUJOURDHUI)]
    a.verifie(len(vivantes) == 1 and vivantes[0]["amount_in_cents"] == 29000, f"Périodes du jour : {vivantes}")


# ── Page agent ──
@scenario("chaque contrat se lit tel qu'il est en base", "rh-agent", "direction", ecrit=True, ordre=20)
def ag1(a):
    for cle, montant, textes in (("bokele", "320,00", ("Permanent",)), ("kalala", "6,00", ("Vacataire", "Heures prestées")),
                                 ("tshibangu", "120,00", ("Conventionné", "0 987 214"))):
        f = fiche_id(a, _agent(cle))
        ouvrir(a, _agent(cle))
        a.voit(re.compile(f["last_name"], re.I))
        a.voit(f["staff_number"])
        a.toucher(POSTE)
        a.voit(f["job_title"])
        a.voit(montant)
        for texte in textes:
            a.voit(texte)


@scenario("une étape vide est refusée et rien n'est écrit", "rh-agent", "direction", ecrit=True, ordre=21)
def ag2(a):
    avant = a.base("select count(*) from staff_members")
    nouvelle(a)
    a.toucher("Continuer")
    a.voit("5 champs à compléter")
    a.verifie(sum(t == "Champ requis" for t in a.textes()) == 5, "Il manque des « Champ requis ».")
    etape_identite(a, ("Vide", "Etape", "Test"), "81234")
    a.toucher("Continuer")
    a.voit("Numéro incomplet (+243 et 9 chiffres)")
    a.taper("812345678", champ=3)
    a.taper("pas-une-adresse", champ=4)
    a.toucher("Continuer")
    a.voit("Adresse e-mail invalide")
    a.taper("", champ=4)
    a.toucher("Continuer")
    a.voit("Sélectionnez un district")
    a.toucher("Continuer")
    a.voit("Champ requis")
    etape_adresse(a)
    a.toucher("Continuer")
    a.voit("Choisissez une catégorie")
    a.toucher("Continuer")
    a.voit("Champ requis")
    a.ordre("pop")
    a.voit("Quitter la création ?")
    a.toucher("Abandonner")
    a.ne_voit_plus("Quitter la création ?")
    a.verifie(a.base("select count(*) from staff_members") == avant, "Une fiche a été écrite.")


@scenario("les trois contrats se créent avec leur montant et leur devise", "rh-agent", "direction", ecrit=True, ordre=22)
def ag3(a):
    _pret(a)
    for i, (noms, pose, attendu) in enumerate((
            (("Trois", "Permanent", "Un"), {"sorte": "Permanent", "montant": "310,50"},
             {"kind": "PERMANENT", "amount_in_cents": 31050, "currency": "USD"}),
            (("Trois", "Vacataire", "Deux"), {"sorte": "Vacataire / Prestataire", "montant": "140", "mode": "Forfait mensuel"},
             {"kind": "VACATAIRE", "pay_mode": "FORFAIT_MENSUEL", "amount_in_cents": 14000, "currency": "USD"}),
            (("Trois", "Convention", "Trois"), {"sorte": "Conventionné", "secope": "1 555 001", "prime": "90"},
             {"kind": "CONVENTIONNE", "secope_number": "1 555 001", "bonus_in_cents": 9000, "bonus_currency": "USD",
              "amount_in_cents": None}))):
        creer(a, noms, f"81000020{i}", "Administratif", "Secrétaire", ENTREE, **pose)
        f = arrivee(a, noms)
        p = a.attendre(lambda: periodes(a, f["id"]), "le contrat")
        ecarts = {k: p[0][k] for k, v in attendu.items() if p[0][k] != v}
        a.verifie(len(p) == 1 and not ecarts, f"{noms} : {ecarts}")
        a.verifie(p[0]["effective_from"] == str(ENTREE), f"Le contrat commence le {p[0]['effective_from']}.")


@scenario("un doublon est signalé, jamais bloqué", "rh-agent", "direction", ecrit=True, ordre=23)
def ag4(a):
    nouvelle(a)
    etape_identite(a, ("bokele", "engambé", "Josiane"), "810000300", "Féminin")
    a.voit(re.compile("Un agent porte déjà ce nom : .*BOKELE", re.I))
    a.toucher("Continuer")
    a.voit("Sélectionnez un district")
    a.ordre("pop")
    a.toucher("Abandonner")
    nouvelle(a)
    etape_identite(a, ("Autre", "Personne", "Rose"), "819023345", "Féminin")
    a.voit(re.compile("Un agent a déjà ce numéro de téléphone : .*BOKELE", re.I))
    a.ordre("pop")
    a.toucher("Abandonner")


@scenario("changer l'identité ne touche pas au contrat", "rh-agent", "direction", ecrit=True, ordre=24)
def ag5(a):
    agent = _agent("bokele")
    _pret(a)
    avant, envois = periodes(a, agent), len(a.relais.appels(f"{ENVOI_CONTRAT}|{ENVOI_CORRECTION}"))
    modifier(a, agent)
    a.taper("josiane@exemple.test", champ=4)
    enregistrer(a)
    a.attendre(lambda: fiche_id(a, agent)["email"] == "josiane@exemple.test", "l'adresse en base", 90)
    a.verifie(periodes(a, agent) == avant, "Le contrat a bougé.")
    a.verifie(len(a.relais.appels(f"{ENVOI_CONTRAT}|{ENVOI_CORRECTION}")) == envois, "Un contrat est parti.")


@scenario("vacataire vers conventionné : une nouvelle période, l'ancienne intacte", "rh-agent", "direction", ecrit=True, ordre=25)
def ag6(a):
    agent = _agent("kalala")
    _pret(a)
    avant = periodes(a, agent)
    modifier(a, agent, POSTE)
    contrat(a, "Conventionné", secope="1 777 002", prime="110")
    a.voit(re.compile("La paie de .* sera calculée en entier sur ce contrat"))
    enregistrer(a)
    apres = a.attendre(lambda: len(periodes(a, agent)) == 2 and periodes(a, agent), "la seconde période", 90)
    a.verifie(apres[0] == avant[0], "L'ancienne période a changé.")
    a.verifie(apres[1]["kind"] == "CONVENTIONNE" and apres[1]["effective_from"] == str(AUJOURDHUI), f"{apres[1]}")
    ouvrir(a, agent, PIECES)
    a.voit("Lettre de désignation")


@scenario("une pièce se joint, se voit, se remplace", "rh-agent", "direction", ecrit=True, ordre=26)
def ag7(a):
    agent = _agent("lokwa")
    _pret(a)
    avant = compte(a, "staff_documents", agent)
    empreintes = []
    for i, geste in enumerate(("Numériser", "Remplacer")):
        chemin = a.dossier / f"piece{i}.pdf"
        chemin.write_bytes(jeu().pdf(f"Contrat de prestation {i}"))
        empreintes.append(hashlib.sha256(chemin.read_bytes()).hexdigest())
        a.fichier(chemin)
        ouvrir(a, agent, PIECES)
        a.toucher(geste, -1)
        a.voit("Importer un fichier")
        a.toucher("Importer un fichier", -1)
        a.voit(re.compile("Joindre au dossier|ajoutée au dossier"))
        if "Joindre au dossier" in a.textes():
            a.toucher("Joindre au dossier")
        a.attendre(lambda: compte(a, "staff_documents", agent) == avant + i + 1, "la pièce en base", 90)
    en_base = a.base(f"select sha256 from staff_documents where staff_member_id = '{agent}' order by created_at desc limit 2")
    a.verifie(en_base.splitlines() == empreintes[::-1], f"Empreintes : {en_base} pour {empreintes}")
    ouvrir(a, agent, PIECES)
    a.voit("3/3")
    a.fichier(None)


@scenario("fiche, contrat et pièce faits hors ligne partent dans l'ordre", "rh-agent", "direction", ecrit=True, ordre=27)
def ag8(a):
    noms = ("Ordre", "Envoi", "Paul")
    _pret(a)
    chemin = a.dossier / "identite.pdf"
    chemin.write_bytes(jeu().pdf("Piece d'identite hors ligne"))
    a.fichier(chemin)
    a.relais.couper()
    creer(a, noms, "810000108", "Administratif", "Censeur", ENTREE, sorte="Permanent", montant="330")
    cherche(a, "Ordre")
    a.toucher(re.search(r"ORDRE.*", "\n".join(a.textes()))[0])
    a.toucher(PIECES)
    a.toucher("Numériser")
    a.toucher("Importer un fichier", -1)
    a.voit(re.compile("Joindre au dossier|ajoutée au dossier"))
    if "Joindre au dossier" in a.textes():
        a.toucher("Joindre au dossier")
    a.voit("ajoutée au dossier")
    debut = len(a.relais.appels("POST .*/sync/staff"))
    a.relais.retablir()
    f = arrivee(a, noms, 120)
    a.attendre(lambda: periodes(a, f["id"]) and compte(a, "staff_documents", f["id"]) == 1, "le contrat et la pièce", 120)
    reussis = [v[1] for v in a.relais.appels("POST .*/sync/staff")[debut:] if v[3] in (200, 201)]
    rangs = [next(i for i, c in enumerate(reussis) if c.endswith(fin)) for fin in ("staff-members", "contracts", "documents")]
    a.verifie(rangs == sorted(rangs), f"Ordre d'envoi : {reussis}")
    a.fichier(None)


@scenario("le brouillon survit à une panne de la tablette", "rh-agent", "direction", ecrit=True, ordre=28)
def ag9(a):
    avant = a.base("select count(*) from staff_members")
    nouvelle(a)
    etape_identite(a, ("Brouillon", "Garde", "Lise"), "810000109", "Féminin")
    a.toucher("Continuer")
    a.voit("Sélectionnez un district")
    a.ordre("pop")
    a.voit("Quitter la création ?")
    a.toucher("Garder le brouillon")
    a.redemarrer()
    a.connexion("direction")
    a.aller(f"{FICHIER}/nouveau")
    a.voit("Brouillon repris")
    a.toucher("Précédent")
    a.attendre(lambda: a.champs()[:3] == ["Brouillon", "Garde", "Lise"], "la saisie d'avant la panne")
    a.ordre("pop")
    a.toucher("Abandonner")
    a.verifie(a.base("select count(*) from staff_members") == avant, "Le brouillon est parti au serveur.")


def _deux_postes(a, agent, tel_ici, tel_ailleurs, ecart):
    """Cette tablette change le téléphone hors ligne ; l'autre le change aussi,
    `ecart` plus tard (ou plus tôt)."""
    _pret(a)
    a.relais.couper()
    modifier(a, agent)
    a.taper(tel_ici, champ=3)
    horloge = maintenant() + ecart
    enregistrer(a)
    second_poste_fiche(a, agent, horloge, phoneNumber=f"+243{tel_ailleurs}")
    a.relais.retablir()
    a.attendre(lambda: a.relais.appels(ENVOI_FICHE)[-1][3] in (200, 201, 409), "la réponse du serveur", 120)


@scenario("deux postes : la saisie la plus récente gagne, ici", "rh-agent", "direction", ecrit=True, ordre=29)
def ag10a(a):
    agent = _agent("ngoyi")
    _deux_postes(a, agent, "811000001", "811000002", timedelta(minutes=-5))
    a.attendre(lambda: fiche_id(a, agent)["phone_number"] == "+243811000001", "la saisie de cette tablette", 90)


@scenario("deux postes : dépassée, la tablette affiche la fiche du serveur", "rh-agent", "direction", ecrit=True, ordre=30)
def ag10b(a):
    agent = _agent("kasongo")
    _deux_postes(a, agent, "811000003", "811000004", timedelta(minutes=2))
    a.verifie(fiche_id(a, agent)["phone_number"] == "+243811000004", "L'ancienne saisie a écrasé la récente.")

    def suit():
        ouvrir(a, agent)
        return any("811000004" in re.sub(r"\s", "", t) for t in a.textes())
    a.attendre(suit, "le numéro du serveur à l'écran", 60)


@scenario("un contrat futur laisse l'actuel en vigueur", "rh-agent", "direction", ecrit=True, ordre=31)
def ag11(a):
    agent, futur = _agent("nsimba"), AUJOURDHUI + timedelta(days=40)
    _pret(a)
    modifier(a, agent, POSTE)
    contrat(a, "Conventionné", secope="1 888 003", prime="100", rang=1)
    dater(a, jour(AUJOURDHUI), futur, -1)
    enregistrer(a)
    a.attendre(lambda: len(periodes(a, agent)) == 2, "la période future", 90)
    cherche(a, "Nsimba Luzolo Béatrice")
    a.voit("Permanent")
    a.verifie("Conventionné" not in a.textes(), "Le contrat futur s'applique déjà.")


@scenario("contrat expiré : contrat à poser, deux pièces exigées", "rh-agent", "direction", ecrit=True, ordre=32)
def ag12(a):
    j, qui = jeu(), direction()
    debut = AUJOURDHUI - timedelta(days=200)
    j.poser_agent(qui, "ag12", ("Expire", "Contrat", "Jean"), "M", j.ADM, "Secrétaire", debut)
    second_poste_contrat(j.fixe("ag12"), debut, j.permanent(200), endsOn=str(AUJOURDHUI - timedelta(days=10)))

    def vu():
        cherche(a, "Expire")
        return "Contrat à poser" in a.textes() and "0/2 pièces" in a.textes()
    a.attendre(vu, "« Contrat à poser » et « 0/2 pièces »", 120)


@scenario("un enseignant créé puis modifié reste un seul enseignant", "rh-agent", "direction", ecrit=True, ordre=34)
def ag14(a):
    noms = ("Prof", "Unique", "Marc")
    _pret(a)
    creer(a, noms, "810000114", "Enseignant", "Enseignant de cours", ENTREE, "Français",
          sorte="Permanent", montant="250")
    f = arrivee(a, noms)
    modifier(a, f["id"])
    a.taper("marc@exemple.test", champ=4)
    enregistrer(a)
    a.attendre(lambda: fiche_id(a, f["id"])["email"] == "marc@exemple.test", "la modification en base", 90)
    a.verifie(compte(a, "teachers", f["id"]) == 1, "Plusieurs lignes d'enseignant.")


@scenario("le grade et la fin prévue traversent une modification", "rh-agent", "direction", ecrit=True, ordre=35)
def ag15(a):
    j, qui = jeu(), direction()
    fin = AUJOURDHUI + timedelta(days=150)
    j.poser_agent(qui, "ag15", ("Grade", "Garde", "Luc"), "M", j.ADM, "Économe", ENTREE, lieu=("Lukunga", "Lingwala", "Lokole"))
    agent = j.fixe("ag15")
    second_poste_fiche(a, agent, maintenant() - timedelta(minutes=1), grade="L2")
    second_poste_contrat(agent, ENTREE, j.permanent(280), endsOn=str(fin))

    def descendu():
        cherche(a, "Grade Garde")
        return any(t.startswith("GRADE GARDE") for t in a.textes())
    a.attendre(descendu, "l'agent sur la tablette", 120)
    modifier(a, agent)
    a.taper("luc@exemple.test", champ=4)
    enregistrer(a)
    a.attendre(lambda: fiche_id(a, agent)["email"] == "luc@exemple.test", "la modification en base", 90)
    a.verifie(fiche_id(a, agent)["grade"] == "L2", "Le grade a disparu.")
    a.verifie([p["ends_on"] for p in periodes(a, agent)] == [str(fin)], "La fin prévue a disparu.")


@scenario("un mois déjà validé ne bouge pas quand le contrat change", "rh-agent", "direction", ecrit=True, ordre=36)
def ag16(a):
    paye = jeu().payer_mois_passe()
    agent = paye["agent"]

    def descendu():
        cherche(a, "Paye Avant")
        return any(t.startswith("PAYE AVANT") for t in a.textes())
    a.attendre(descendu, "l'agent sur la tablette", 120)
    modifier(a, agent, POSTE)
    a.taper("450", champ=1)
    enregistrer(a)
    p = a.attendre(lambda: len(periodes(a, agent)) == 2 and periodes(a, agent), "la nouvelle période", 90)
    a.verifie(p[1]["amount_in_cents"] == 45000, f"{p[1]}")
    a.verifie(jeu().lignes_payees(paye["mois"]) == paye["lignes"], "La paie validée a changé.")


@scenario("même date, autre montant : une correction, pas une période", "rh-agent", "direction", ecrit=True, ordre=37)
def ag17(a):
    agent = _agent("mbala")
    _pret(a)
    avant = periodes(a, agent)
    debut = date.fromisoformat(avant[0]["effective_from"])
    modifier(a, agent, POSTE)
    a.taper("130", champ=1)
    dater(a, jour(AUJOURDHUI), debut, -1)
    a.voit("il sera corrigé, pas ajouté")
    enregistrer(a)
    apres = a.attendre(lambda: periodes(a, agent) != avant and periodes(a, agent), "la correction", 90)
    a.verifie(len(apres) == 1 and apres[0]["amount_in_cents"] == 13000 and apres[0]["effective_from"] == str(debut), f"{apres}")
    a.verifie(int(a.base(f"select count(*) from staff_contracts where staff_member_id = '{agent}' "
                         "and corrected_at is not null")) == 1, "L'ancienne période n'est pas marquée corrigée.")


@scenario("enregistrer sans rien changer n'envoie rien", "rh-agent", "direction", ecrit=True, ordre=38)
def ag18(a):
    _pret(a)
    avant = len(a.relais.appels("POST .*/sync/staff"))
    modifier(a, _agent("mbuyi"), POSTE)
    a.toucher("Enregistrer")
    a.voit(re.compile("Aucun changement à enregistrer|Fiche mise à jour"))
    a.ne_voit_pas("Fiche mise à jour")
    _pret(a)
    a.verifie(len(a.relais.appels("POST .*/sync/staff")) == avant, "Un envoi est parti.")


# ── Droits ──
@scenario("le secrétariat crée l'agent, sans jamais voir un montant", "rh-droits", "secretariat", ecrit=True, ordre=50)
def ag13_secretariat(a):
    noms = ("Relais", "Contrat", "Anne")
    _pret(a)
    creer(a, noms, "810000113", "Administratif", "Secrétaire", ENTREE)
    f = arrivee(a, noms)
    a.verifie(periodes(a, f["id"]) == [], "Le secrétariat a posé un contrat.")
    cherche(a, "Relais")
    a.voit("Contrat à poser")
    ouvrir(a, _agent("bokele"), POSTE)
    a.voit("Ce compte ne voit pas la rémunération.")
    a.ne_voit_pas(r"320,00")
    # DR2 : ce que l'appareil n'a jamais demandé ne peut pas être dessus.
    a.verifie(not [v for v in a.relais.appels("GET .*/sync/staff-contracts") if v[3] == 200], "Des montants sont descendus.")


@scenario("la comptabilité pose le contrat, sans jamais voir une pièce", "rh-droits", "comptabilite", ecrit=True, ordre=51)
def ag13_comptabilite(a):
    f = fiche(a, "Relais", "Contrat")
    a.verifie(f, "Le secrétariat n'a pas créé l'agent.")
    pieces = len([v for v in a.relais.appels("GET .*/sync/staff-documents") if v[3] == 200])
    _pret(a)
    cherche(a, "Relais")
    a.ne_voit_pas("Dossiers à compléter")
    a.ne_voit_pas("Nouvel agent")
    modifier(a, f["id"], POSTE)
    contrat(a, "Permanent", montant="260", rang=0)
    enregistrer(a)
    p = a.attendre(lambda: periodes(a, f["id"]), "le contrat en base", 90)
    a.verifie(len(p) == 1 and p[0]["amount_in_cents"] == 26000, f"{p}")
    a.verifie(len([v for v in a.relais.appels("GET .*/sync/staff-documents") if v[3] == 200]) == pieces,
              "Des pièces sont descendues.")
    # U2 : le nombre de dossiers incomplets, lui, se voit au tableau de bord.
    a.aller("/home/rh-personnel-tableau-de-bord")
    a.voit("Dossiers à compléter")


@scenario("le préfet lit les fiches, sans montant, pièce ni modification", "rh-droits", "prefet", ecrit=True, ordre=52)
def dr1_prefet(a):
    montants = len([v for v in a.relais.appels("GET .*/sync/staff-(contracts|documents)") if v[3] == 200])
    _pret(a)
    a.aller("/home/rh-personnel-tableau-de-bord")
    a.voit("Dossiers à compléter")
    cherche(a, "Bokele")
    a.ne_voit_pas("Nouvel agent")
    ouvrir(a, _agent("bokele"), POSTE)
    a.ne_voit_pas("Modifier le profil")
    a.ne_voit_pas(r"320,00")
    a.voit("Permanent")
    a.verifie(len([v for v in a.relais.appels("GET .*/sync/staff-(contracts|documents)") if v[3] == 200]) == montants,
              "Des montants ou des pièces sont descendus.")
