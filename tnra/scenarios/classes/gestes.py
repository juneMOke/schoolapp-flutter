"""Les gestes communs aux scénarios de Classes : les pages, le « second poste »
(l'API) et la lecture de la base, qui sert de preuve indépendante."""
import functools
import http.client
import json
import re
import sys
import time
import urllib.error
import urllib.request
import uuid
from datetime import datetime, timezone
from pathlib import Path

from scenarios import scenario  # noqa: F401

TABLEAU, REPARTITION, LISTES = "/home/classes-dashboard", "/home/organisation", "/home/classes-list"


@functools.cache
def jeu():
    sys.path.insert(0, str(Path(__file__).parents[2] / "jeux"))
    import classes
    return classes


# ── Écran ──
def lisse(texte):
    return re.sub(r"[\u00a0\u202f\u2009]", " ", texte).replace("\u2212", "-").replace("’", "'")


def lit(a):
    return [lisse(t) for t in a.textes()]


def montre(a, *textes, delai=45):
    """Chaque texte finit par s'afficher ; espaces, apostrophes et casse à plat."""
    for t in textes:
        def la(t=t):
            return any(t.search(v) if isinstance(t, re.Pattern) else lisse(t).casefold() in v.casefold() for v in lit(a))
        a.attendre(la, f"« {getattr(t, 'pattern', t)} »", delai)


def cache(a, *textes):
    vus = [v.casefold() for v in lit(a)]
    for t in textes:
        a.verifie(not any(lisse(t).casefold() in v for v in vus), f"« {t} » ne devrait pas s'afficher.")


def entrer(a):
    """La direction de R entre aussi dans T : l'app demande d'abord quelle école ouvrir."""
    a.attendre(lambda: not a.adresse().startswith("/splash"), "la fin du démarrage", 60)
    if not a.adresse().startswith("/ecoles"):
        return
    a.format("poste")
    montre(a, "Gombe", "Entrer")
    lignes = a.lignes()
    gombe = next(l for l in lignes if lisse(l[4]).startswith("Gombe"))
    x, y, l, h, _ = min((l for l in lignes if lisse(l[4]) == "Entrer"), key=lambda l: abs(l[1] - gombe[1]) + abs(l[0] - gombe[0]))
    a.toucher_point(x + l // 2, y + h // 2)
    a.attendre(lambda: not a.adresse().startswith(("/ecoles", "/splash")), "l'ouverture de l'école", 60)


_synchronise = set()


def premiere_synchro(a):
    """Après une installation, les écrans se remplissent flux par flux : on attend le voyant daté."""
    ici = a.session()["ecole"]
    if ici not in _synchronise:
        a.format("poste")
        a.attendre(lambda: any(re.match("À jour · ", t) for t in lit(a)), "la première synchronisation", 180)
        _synchronise.add(ici)


def ouvrir(a, page, attendu=None, taille=(1440, 2200), **question):
    """La page relue depuis l'accueil, assez haute pour tout montrer."""
    a.fermer()
    entrer(a)
    premiere_synchro(a)
    a.format(taille)
    a.aller("/home")
    a.attendre(lambda: a.adresse() == "/home", "l'accueil", 20)
    a.aller(page, **question)
    a.charge()
    if attendu:
        montre(a, attendu)


def ouvrir_niveau(a, code, attendu=None, **options):
    ouvrir(a, REPARTITION, attendu, level=niveau(code), **options)


def ligne(a, texte, n=0):
    """(x, y, l, h) du n-ième texte qui contient `texte`."""
    vus = [l for l in a.lignes() if lisse(texte) in lisse(l[4])]
    a.verifie(len(vus) > n, f"« {texte} » introuvable.")
    return vus[n][:4]


def centre(l):
    return l[0] + l[2] // 2, l[1] + l[3] // 2


def nom(e):
    return f"{e['nom']} {e['post']} {e['prenom']}"


# ── Second poste ──
@functools.cache
def poste(email):
    return jeu().rh.connexion(email)


def api(methode, chemin, corps=None, qui=None):
    """(code, corps) : un refus se lit, il n'arrête rien."""
    qui = qui or jeu().DIRECTION
    r = urllib.request.Request(jeu().rh.API + chemin, None if corps is None else json.dumps(corps).encode(), method=methode,
                               headers={"Content-Type": "application/json", "Authorization": f"Bearer {poste(qui)['jeton']}"})
    try:
        with urllib.request.urlopen(r, timeout=120) as rep:
            lu = rep.read()
            return rep.status, (json.loads(lu) if lu[:1] in (b"{", b"[") else lu)
    except urllib.error.HTTPError as e:
        if e.code == 401:
            poste.cache_clear()
            return api(methode, chemin, corps, qui)
        try:
            lu = e.read()
        except http.client.IncompleteRead as coupe:
            lu = coupe.partial
        return e.code, (json.loads(lu) if lu[:1] == b"{" else {})


def maintenant():
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%S.%f")[:-3] + "Z"


def deplacer_ailleurs(code, coups, genre="TRANSFER", quand=None, annule=None, qui=None):
    """Le même geste, fait sur un autre poste : [(élève, de, vers)]."""
    qui = qui or jeu().DIRECTION
    return api("POST", "/sync/classroom-movements", {"authorId": poste(qui)["id"], "movement": {
        "id": str(uuid.uuid4()), "academicYearId": annee(), "schoolLevelId": niveau(code), "kind": genre, "revertsId": annule,
        "movedAt": quand or maintenant(),
        "moves": [{"studentId": e, "fromClassroomId": de, "toClassroomId": vers} for e, de, vers in coups]}}, qui)


# ── Base ──
_base = [None]


def lire(requete):
    """Une requête de lecture ; une ligne = un tuple de textes."""
    lu = _base[0].base(requete)
    return [tuple(l.split("|")) for l in lu.splitlines()]


def base(a):
    _base[0] = a


def ecole(email=None):
    return lire(f"select school_id from app_user where email = '{email or jeu().DIRECTION}'")[0][0]


def annee(email=None, nom_="2026-2027"):
    return lire(f"select id from academic_years where school_id = '{ecole(email)}' and name = '{nom_}'")[0][0]


def niveau(code, email=None):
    return lire("select l.id from school_levels l join school_level_groups g on g.id = l.level_group_id "
                f"where g.academic_year_id = '{annee(email)}' and l.catalog_level_code = '{code}'")[0][0]


def cycle(code, email=None):
    """Le cycle du niveau, comme l'adresse des Listes le retient."""
    return lire(f"select level_group_id from school_levels where id = '{niveau(code, email)}'")[0][0]


def classes(code, email=None):
    """[(id, nom)] du niveau, dans l'ordre des noms."""
    return lire(f"select id, name from classrooms where school_level_id = '{niveau(code, email)}' order by name")


def places(code, email=None):
    """{élève: classe} des élèves du niveau, désactivés compris."""
    return dict(lire("select m.student_id, m.classroom_id from classroom_members m join classrooms c on c.id = m.classroom_id "
                     f"where c.school_level_id = '{niveau(code, email)}'"))


def effectifs(code, email=None):
    """[(filles, garçons)] actifs, classe par classe."""
    return [(int(f), int(g)) for _, f, g in lire(
        "select c.name, count(m.*) filter (where m.student_gender = 'FEMALE'), count(m.*) filter (where m.student_gender = 'MALE') "
        "from classrooms c left join classroom_members m on m.classroom_id = c.id and m.status = 'ACTIVE' "
        f"where c.school_level_id = '{niveau(code, email)}' group by 1 order by 1")]


def mouvements(code, genre=None):
    return lire(f"select id, kind from classroom_movements where school_level_id = '{niveau(code)}'"
                + (f" and kind = '{genre}'" if genre else "") + " order by moved_at")


def totaux(email=None, an="2026-2027"):
    """(classes, actifs, filles, garçons, inactifs) de l'année."""
    y = annee(email, an)
    m = lire("select count(*) filter (where status = 'ACTIVE'), count(*) filter (where status = 'ACTIVE' and student_gender = 'FEMALE'), "
             "count(*) filter (where status = 'ACTIVE' and student_gender = 'MALE'), count(*) filter (where status = 'INACTIVE') "
             f"from classroom_members where academic_year_id = '{y}'")[0]
    return tuple(map(int, (lire(f"select count(*) from classrooms where academic_year_id = '{y}'")[0][0], *m)))


def parti(a, delai=60):
    """Tout ce que la tablette attendait d'envoyer est parti."""
    a.attendre(lambda: a.session()["attente"] == 0, "la fin de l'envoi", delai)
    a.verifie(a.session()["erreurs"] == 0, "Un geste est resté en erreur.")


def hors_ligne(a):
    a.verifie(a.relais, "Ce scénario demande TNRA_PORT_RELAIS.")
    a.relais.debrancher()
    time.sleep(1)


def texte_pdf(octets):
    import subprocess
    r = subprocess.run(["pdftotext", "-layout", "-", "-"], input=octets, capture_output=True, timeout=60)
    return lisse(r.stdout.decode())
