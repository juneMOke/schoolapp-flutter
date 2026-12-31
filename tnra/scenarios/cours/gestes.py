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
    temoins = {}

    def demander(suite, corps=None):
        """Comme le navigateur du parent : les témoins gardés, et celui du CSRF redit en en-tête."""
        entetes = {"Content-Type": "application/json", "Cookie": "; ".join(f"{n}={v}" for n, v in temoins.items())}
        entetes |= {"X-XSRF-TOKEN": v for n, v in temoins.items() if "XSRF" in n.upper() or "CSRF" in n.upper()}
        r = urllib.request.Request(f"{outils().API}/parent/{suite}", json.dumps(corps).encode() if corps else None, headers=entetes)
        try:
            rep = urllib.request.urlopen(r, timeout=30)
        except urllib.error.HTTPError as e:
            rep = e
        with rep:
            for t in rep.headers.get_all("Set-Cookie") or []:
                nom, valeur = t.split(";")[0].split("=", 1)
                temoins[nom] = valeur
            return rep.status, rep.read()

    demander("auth/me")
    code, corps = demander("auth/session", {"token": jeton})
    a.verifie(code < 300, f"Portail parent fermé : {code} {corps[:200]}")

    def lire(suite):
        code, corps = demander(f"children/{eleve}/{suite}")
        a.verifie(code == 200, f"Portail parent, {suite} : {code} {corps[:200]}")
        return json.loads(corps)
    return lire


def dater(a, ancienne, jour, place=0):
    """Choisit un jour dans le calendrier. `ancienne` : ce que montre le champ, « jj/mm/aaaa » s'il est vide."""
    a.toucher(ancienne, place)
    a.voit("OK")
    a.taper(jour) if a.champs() else None
    a.toucher("OK", -1)
    a.ne_voit_plus("OK")


def continuer(a, *etapes):
    """« Continuer » jusqu'à la vérification ; chaque étape se reconnaît à sa question."""
    for etape in etapes or ("Qu'est-ce qui est au programme ?", "Quelles questions ?", "Tout est juste ?"):
        a.toucher("Continuer")
        montre(a, etape)


def pause(secondes=1.0):
    time.sleep(secondes)
