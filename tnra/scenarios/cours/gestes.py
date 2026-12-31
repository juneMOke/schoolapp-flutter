"""Les gestes communs aux scénarios du module Cours. La date simulée est un mardi de cours, 10:30."""
import functools
import json
import os
import re
import sys
import time
import urllib.error
import urllib.request
import uuid

EDT, EVALUATIONS, JOURNAL = "/home/timetable", "/home/my-courses", "/home/class-journal"
AUJOURDHUI, DEMAIN, CONGE = "2027-01-12", "2027-01-13", "2027-01-15"
ALGEBRE, SEPTIEME, SEPTIEME_B = "Algèbre", "7ème Année", "7ème Année B"


@functools.cache
def outils():
    sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "..", "jeux"))
    import agenda
    return agenda


# ── Écran ──
def lisse(texte):
    return re.sub(r"[\u00a0\u202f\u2009]", " ", texte).replace("’", "'")


def lit(a):
    return [lisse(t) for t in a.textes()]


def montre(a, *textes, delai=30):
    for t in textes:
        a.attendre(lambda t=t: any(t.search(v) if isinstance(t, re.Pattern) else lisse(t).casefold() in v.casefold() for v in lit(a)),
                   f"« {getattr(t, 'pattern', t)} »", delai)


def cache(a, *textes):
    for t in textes:
        a.verifie(not any(lisse(t).casefold() in v.casefold() for v in lit(a)), f"« {t} » ne devrait pas s'afficher.")


def ouvrir(a, page, attendu=None, format="poste", **question):
    a.fermer()
    a.format(format)
    a.aller("/home")
    a.aller(page, **question)
    a.charge()
    if attendu:
        montre(a, attendu)


def tout_parti(a, delai=45):
    """La file de l'appareil est vide, sans rien en erreur."""
    a.attendre(lambda: (lambda s: s["attente"] == 0 and s["erreurs"] == 0)(a.session()), "la file vide", delai)


def couper_reseau(a):
    a.relais.debrancher()
    a.ordre("reseau", on=0)


def rendre_reseau(a):
    a.relais.retablir()
    a.ordre("reseau", on=1)


# ── Second poste ──
def poste(role="enseignant"):
    return outils().connexion(os.environ[f"TNRA_{role.upper()}_EMAIL"])


def api(methode, chemin, corps=None, role="enseignant"):
    """(code, corps) : un refus se lit, il n'arrête rien."""
    r = urllib.request.Request(outils().API + chemin, None if corps is None else json.dumps(corps).encode(), method=methode,
                               headers={"Content-Type": "application/json", "Authorization": f"Bearer {poste(role)['jeton']}"})
    try:
        with urllib.request.urlopen(r, timeout=60) as rep:
            return rep.status, json.loads(rep.read() or b"null")
    except urllib.error.HTTPError as e:
        return e.code, json.loads(e.read() or b"{}")


# ── Base ──
def lignes(a, requete):
    return [l.split("|") for l in a.base(requete).splitlines() if l]


def enseignant(a):
    return a.base(f"select id from teachers where email = '{os.environ['TNRA_ENSEIGNANT_EMAIL']}'")


@functools.cache
def _cours(branche, classe, email):
    return outils().base(
        "select c.id from cours c join teachers t on t.id = c.teacher_id join ligne_bareme l on l.id = c.ligne_bareme_id join branche b "
        f"on b.id = l.branche_id join classrooms k on k.id = c.classroom_id where t.email = '{email}' and b.nom = '{branche}' "
        f"and k.name = '{classe}'")


def cours(branche=ALGEBRE, classe=SEPTIEME):
    return _cours(branche, classe, os.environ["TNRA_ENSEIGNANT_EMAIL"])


def evaluation(a, titre, champ="id", classe=SEPTIEME, branche=ALGEBRE):
    return a.base(f"select {champ} from evaluation where titre like '%{titre}' and cours_id = '{cours(branche, classe)}'")


def attend_base(a, lire, attendu, quoi, delai=45):
    vu = [None]

    def pareil():
        vu[0] = lire()
        return vu[0] == attendu
    try:
        a.attendre(pareil, quoi, delai)
    except Exception:
        a.verifie(False, f"{quoi} : {vu[0]!r} au lieu de {attendu!r}")


def parent(a, eleve):
    """Ouvre le portail comme le parent de cet élève : une fonction qui lit une adresse de l'enfant."""
    jeton = uuid.uuid4().hex + uuid.uuid4().hex
    tuteur = a.base(f"select parent_id from student_parent where student_id = '{eleve}' limit 1")
    outils().base("insert into parent_magic_link (id, token_hash, parent_id, issued_at, expires_at) values (gen_random_uuid(), "
                  f"encode(sha256(convert_to('{jeton}', 'UTF8')), 'hex'), '{tuteur}', now(), now() + interval '1 hour')")
    r = urllib.request.Request(outils().API + "/parent/auth/session", json.dumps({"token": jeton}).encode(),
                               headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(r, timeout=30) as rep:
        temoin = rep.headers["Set-Cookie"].split(";")[0]

    def lire(suite):
        q = urllib.request.Request(f"{outils().API}/parent/children/{eleve}/{suite}", headers={"Cookie": temoin})
        with urllib.request.urlopen(q, timeout=30) as rep:
            return json.loads(rep.read())
    return lire


def pause(secondes=1.0):
    time.sleep(secondes)
