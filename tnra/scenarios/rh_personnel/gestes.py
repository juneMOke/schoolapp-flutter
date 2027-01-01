"""Les gestes communs aux scénarios RH · Personnel : ouvrir, remplir, poser,
et le « second poste », qui passe par l'API du serveur."""
import datetime as dt
import functools
import os
import re
import time
import sys
import uuid
from pathlib import Path

FICHIER = "/home/rh-personnel-fichier"
ENVOI_FICHE = r"POST .*/sync/staff-members$"
ENVOI_CONTRAT = r"POST .*/sync/staff-members/[^/]+/contracts$"
ENVOI_CORRECTION = r"POST .*/sync/staff-contract-corrections$"
ENVOI_PIECE = r"POST .*/sync/staff-members/[^/]+/documents$"
AUJOURDHUI = dt.date.today()
IMPORTER = "\U000f026b"  # l'icône d'import, lue comme un texte


def jour(d):
    return d.strftime("%d/%m/%Y")


@functools.cache
def jeu():
    """Le jeu de données : ses identifiants fixes et ses appels à l'API."""
    sys.path.insert(0, str(Path(__file__).parents[2] / "jeux"))
    import rh_personnel
    return rh_personnel


def ecole(compte="DIRECTION"):
    return f"(select school_id from app_user where email = '{os.environ[f'TNRA_{compte}_EMAIL']}')"


def direction():
    return jeu().connexion(jeu().ECOLE)


# ── Lire la base ──
def fiche(a, nom, postnom):
    """L'agent enregistré, colonnes nommées ; `None` s'il n'y est pas."""
    import json
    lu = a.base(f"select row_to_json(m) from staff_members m where school_id = {ecole()} "
                f"and upper(last_name) = '{nom.upper()}' and upper(middle_name) = '{postnom.upper()}'")
    lignes = lu.splitlines()
    a.verifie(len(lignes) < 2, f"{len(lignes)} fiches pour {nom} {postnom}.")
    return json.loads(lignes[0]) if lignes else None


def fiche_id(a, cle):
    import json
    return json.loads(a.base(f"select row_to_json(m) from staff_members m where id = '{cle}'"))


def periodes(a, agent):
    """Les périodes vivantes, de la plus ancienne à la plus récente."""
    import json
    return [json.loads(l) for l in a.base(
        f"select row_to_json(c) from staff_contracts c where staff_member_id = '{agent}' "
        "and corrected_at is null order by effective_from").splitlines()]


def compte(a, table, agent):
    return int(a.base(f"select count(*) from {table} where staff_member_id = '{agent}'"))


# ── L'écran ──
def ouvrir(a, agent, onglet=None):
    a.aller(f"{FICHIER}/{agent}")
    a.voit("Identité & contacts")
    if onglet:
        a.toucher(onglet)


def modifier(a, agent, onglet=None):
    ouvrir(a, agent)
    a.toucher("Modifier le profil")
    a.voit("MODIFICATION DU PROFIL")
    if onglet:
        a.toucher(onglet)


def choisir(a, liste, option):
    a.toucher(liste)
    a.voit(option)
    a.toucher(option, -1)


def dater(a, ancienne, nouvelle, n=0):
    """`ancienne` : ce que montre le champ, « jj/mm/aaaa » s'il est vide."""
    a.toucher(ancienne, n)
    a.voit("OK")
    a.taper(jour(nouvelle))
    a.toucher("OK", -1)


def joindre(a, chemin, n=-1):
    """Importe un fichier sur la ligne `n`. Jamais « Numériser » : il ouvrirait
    la caméra du poste."""
    a.fichier(chemin)
    a.toucher(IMPORTER, n)
    a.voit(re.compile("Joindre au dossier|joutée au dossier"))
    if "Joindre au dossier" in a.textes():
        a.toucher("Joindre au dossier")
    a.voit("joutée au dossier")
    a.fichier(None)


def nouvelle(a):
    a.aller(f"{FICHIER}/nouveau")
    a.voit(re.compile("^Nouvel agent · étape", re.I))
    if "Recommencer" in a.textes():  # un parcours interrompu a laissé son brouillon
        a.toucher("Recommencer")
        a.ne_voit_plus("Recommencer")


def etape_identite(a, noms, tel, sexe="Masculin"):
    for rang, mot in enumerate((*noms, tel)):
        a.taper(mot, champ=rang)
    a.toucher(sexe)


def etape_adresse(a):
    choisir(a, "Sélectionnez un district", "Lukunga")
    choisir(a, "Sélectionnez une commune", "Lingwala")
    choisir(a, "Sélectionnez un quartier", "Lokole")


def etape_poste(a, categorie, fonction, entree, matiere=None):
    choisir(a, "Choisissez une catégorie", categorie)
    a.ne_voit_plus("Choisissez d'abord une catégorie")
    choisir(a, "Choisir", fonction)
    dater(a, "jj/mm/aaaa", entree)
    if matiere:
        a.taper(matiere, champ=0)
        a.toucher(matiere, -1)


def contrat(a, sorte, montant=None, secope=None, prime=None, mode="Heures prestées", rang=2):
    """`rang` : celui du montant ; 2 pour un enseignant, 1 sinon."""
    a.toucher(sorte, -1)
    if sorte.startswith("Vacataire"):
        a.toucher(mode, -1)
    if secope:
        a.taper(secope, champ=rang)
        if prime:
            a.taper(prime, champ=rang + 1)
    else:
        a.taper(montant, champ=rang)


def creer(a, noms, tel, categorie, fonction, entree, matiere=None, **pose):
    """Une création entière, jusqu'au retour au Fichier."""
    nouvelle(a)
    etape_identite(a, noms, tel)
    a.toucher("Continuer")
    etape_adresse(a)
    a.toucher("Continuer")
    etape_poste(a, categorie, fonction, entree, matiere)
    if pose:
        contrat(a, **pose, rang=2 if categorie == "Enseignant" else 1)
    a.toucher("Continuer")
    a.toucher("Enregistrer l'agent")
    a.voit("ajouté au fichier")


def enregistrer(a):
    a.toucher("Enregistrer")
    # Le message d'un enregistrement précédent peut encore être affiché : c'est
    # le retour en consultation qui dit que celui-ci est écrit.
    a.voit("Modifier le profil")
    a.voit("Fiche mise à jour")


def cherche(a, mot):
    a.aller(FICHIER)
    a.voit(re.compile(r"^\d+ agents? · enseignants"))
    a.taper(mot, champ=0)


def retrouve(a, mot):
    """Comme `cherche`, en rouvrant l'écran : c'est à l'ouverture qu'il tire ce
    qu'un autre poste vient d'écrire."""
    a.aller("/home")
    a.voit("Accueil")
    cherche(a, mot)
    time.sleep(1.5)  # la recherche se pose ; l'appelant réessaie si rien n'est descendu


def descendus(a, flux):
    """Ce que le serveur a rendu du flux depuis la dernière connexion, tirage
    de la connexion compris : ce qui précède est à un autre compte."""
    vus = a.relais.appels("")
    debut = max(i for i, v in enumerate(vus) if v[0] == "POST" and v[1].endswith("/auth/login"))
    return [v for v in vus[debut:] if v[0] == "GET" and v[3] == 200 and re.search(f"/sync/staff-{flux}", v[1])]


def arrivee(a, noms, delai=90):
    """La fiche une fois en base, son numéro donné par le serveur."""
    return a.attendre(lambda: fiche(a, noms[0], noms[1]), f"{noms[0]} dans la base", delai)


# ── Le second poste ──
def second_poste_fiche(a, agent, horloge, **change):
    """Réécrit la fiche par l'API, comme une autre tablette à l'heure `horloge`."""
    f, qui = fiche_id(a, agent), direction()
    matieres = a.base(f"select branche from staff_member_branches where staff_member_id = '{agent}' order by position")
    corps = {"id": agent, "lastName": f["last_name"], "middleName": f["middle_name"], "firstName": f["first_name"],
             "sex": f["sex"], "birthDate": f["birth_date"], "phoneNumber": f["phone_number"], "email": f["email"],
             "city": f["city"], "district": f["district"], "municipality": f["municipality"],
             "neighborhood": f["neighborhood"], "address": f["address"], "category": f["category"],
             "jobTitle": f["job_title"], "grade": f["grade"], "entryDate": f["entry_date"],
             "branches": matieres.splitlines(), "diplomas": [],
             "clientUpdatedAt": horloge.isoformat(timespec="milliseconds").replace("+00:00", "Z"), **change}
    return jeu().appel("POST", "/sync/staff-members", {"authorId": qui["id"], "staffMember": corps}, qui["jeton"])


def second_poste_contrat(agent, debut, corps, **plus):
    qui, cle = direction(), str(uuid.uuid4())
    jeu().appel("POST", f"/sync/staff-members/{agent}/contracts", {"authorId": qui["id"], "contract": {
        "id": cle, "effectiveFrom": str(debut), "recordedAt": maintenant().isoformat(timespec="milliseconds")
        .replace("+00:00", "Z"), **corps, **plus}}, qui["jeton"])
    return cle


def maintenant():
    return dt.datetime.now(dt.timezone.utc)
