"""La Répartition des élèves (RE1 à RE36), école R. Chaque écriture se lit
ensuite dans la base ; un niveau ne sert qu'à un groupe de scénarios."""
import re
from collections import Counter

from scenarios.classes.gestes import (LISTES, REPARTITION, TABLEAU, base, centre, classes, deplacer_ailleurs, effectifs,
                                      hors_ligne, jeu, lire, ligne, lisse, maintenant, montre, mouvements, nom, ouvrir, ouvrir_niveau,
                                      parti, places, scenario, totaux)

PAGE, QUI = "classes-repartition", "direction"


def _inscrits(code):
    from scenarios.classes.gestes import niveau
    return int(lire(f"select count(*) from enrollments where school_level_id = '{niveau(code)}'")[0][0])


def _eleve(texte):
    famille, post, prenom = texte.split()
    return lire("select student_id from enrollments e join students s on s.id = e.student_id "
                f"where upper(s.last_name) = '{famille}' and upper(s.surname) = '{post}' and upper(s.first_name) = '{prenom.upper()}' "
                f"and e.school_id = (select school_id from app_user where email = '{jeu().DIRECTION}')")[0][0]


def _appliquer(a):
    a.toucher("Voir l'aperçu de la répartition")
    montre(a, "Aperçu : rien n'est encore enregistré")
    a.toucher("Appliquer la répartition")
    montre(a, "Répartition appliquée")


@scenario("les tuiles et leurs filtres (RE1)", PAGE, QUI, ordre=10)
def re1(a):
    base(a)
    ouvrir(a, REPARTITION, "Répartition des élèves")
    n = totaux()
    inscrits = int(lire(f"select count(*) from enrollments where academic_year_id = (select academic_year_id from classrooms where id = '{classes('P1')[0][0]}')")[0][0])
    montre(a, re.compile(rf"^{inscrits - n[1] - n[4]}$"), "sans classe pour l'instant", "3ème maternelle", "7ème (CTEB)", "3ème primaire")
    montre(a, "Réparti · écart de 7", "+ 3 inscrits à placer")
    a.toucher("Classe unique")
    montre(a, "1ère maternelle", "Inscrits automatiquement dans la classe")
    a.toucher("Tous")
    montre(a, "1ère primaire", "Réparti · équilibré")
    a.capture("classes-repartition-tous")


@scenario("l'aperçu n'écrit rien (RE2)", PAGE, QUI, ordre=11)
def re2(a):
    base(a)
    ouvrir_niveau(a, "M3", "44 élèves à répartir dans 2 classes")
    depuis = a.relais.rang()
    a.toucher("Voir l'aperçu de la répartition")
    montre(a, "Aperçu : rien n'est encore enregistré", "12 F", "10 G", "11 F", "11 G")
    a.toucher("Annuler", -1)
    montre(a, "44 élèves à répartir dans 2 classes")
    a.verifie(not a.relais.passages("POST .*classroom-movements", depuis), "Une requête est partie.")
    a.verifie(not places("M3"), "Des élèves ont été placés.")


@scenario("déjà au mieux : rien ne part (RE10)", PAGE, QUI, ordre=12)
def re10(a):
    base(a)
    ouvrir_niveau(a, "P1", "1ère primaire")
    a.toucher("Rééquilibrer")
    montre(a, "Déjà au mieux")
    a.toucher("Fermer", -1)


@scenario("recherche dans le niveau, adresse rouverte (RE15)", PAGE, QUI, ordre=13)
def re15(a):
    base(a)
    ouvrir_niveau(a, "P1", "KASENGA MBOMBO Grâce")
    a.taper("elie", champ=0)
    montre(a, "KABONGO ILUNGA Élie", "MWAMBA KABEYA Élie")
    a.ne_voit_plus("KASENGA MBOMBO Grâce")
    ou = a.adresse()
    a.verifie("level=" in ou, f"Le niveau manque à l'adresse : {ou}")
    a.toucher("Retour aux niveaux")
    montre(a, "Niveaux à traiter")
    ouvrir_niveau(a, "HG-SCI-1", "Placé à la main")


@scenario("répartir un niveau : ce qui est montré est ce qui est enregistré (RE3)", PAGE, QUI, ecrit=True, ordre=20)
def re3(a):
    base(a)
    ouvrir_niveau(a, "M3", "44 élèves à répartir dans 2 classes", taille=(1440, 3600))
    a.toucher("Voir l'aperçu de la répartition")
    montre(a, "Aperçu : rien n'est encore enregistré")
    # L'aperçu ne montre que des initiales : la classe A à gauche, la B à droite.
    vus = [(re.sub(r"[^A-Z]", "", lisse(l[4])), l[0]) for l in a.lignes()
           if l[1] > 80 and re.fullmatch(r"[A-Z]{2}", lisse(l[4]).strip())]  # sous la barre du haut et son badge d'école
    bord = ligne(a, "3ème maternelle B")[0] - 60  # la carte de la classe B commence avant son nom
    a.toucher("Appliquer la répartition")
    montre(a, "Répartition appliquée : 44 élèves placés dans 2 classes")
    parti(a)
    a.verifie(effectifs("M3") == [(12, 10), (11, 11)], f"En base : {effectifs('M3')}")
    a.verifie(len(mouvements("M3", "DISTRIBUTION")) == 1, "Un seul mouvement attendu.")
    a.verifie(len(vus) == 44, f"{len(vus)} initiales dans l'aperçu au lieu de 44.")
    a_, b_ = [c for c, _ in classes("M3")]
    for classe, montrees in ((a_, [i for i, x in vus if x < bord]), (b_, [i for i, x in vus if x >= bord])):
        en_base = [lisse(f"{n[0]}{p[0]}").upper() for n, p in lire(
            f"select student_last_name, student_first_name from classroom_members where classroom_id = '{classe}' and status = 'ACTIVE'")]
        a.verifie(Counter(montrees) == Counter(en_base), f"Aperçu et base diffèrent : {Counter(montrees) - Counter(en_base)}")


@scenario("trois classes : écarts d'un élève au plus (RE4)", PAGE, QUI, ecrit=True, ordre=21)
def re4(a):
    base(a)
    ouvrir_niveau(a, "CTEB7", "68 élèves à répartir dans 3 classes")
    _appliquer(a)
    parti(a)
    vus = effectifs("CTEB7")
    for rang in (0, 1):
        n = [e[rang] for e in vus]
        a.verifie(max(n) - min(n) <= 1, f"Écart trop grand : {vus}")
    a.verifie(sum(map(sum, vus)) == 68, f"{vus}")


@scenario("placer un élève, puis les autres d'un geste, puis annuler (RE7, RE8)", PAGE, QUI, ecrit=True, ordre=22)
def re8(a):
    base(a)
    ouvrir_niveau(a, "P3", "3 élèves à placer")
    avant = places("P3")
    a.toucher("Placer")
    montre(a, "Placer un élève", "Recommandée")
    a.toucher("3ème primaire B", -1)
    montre(a, "2 élèves à placer")
    parti(a)
    a.verifie(len(places("P3")) == len(avant) + 1, "Un élève attendu en base.")
    a.toucher("Placer automatiquement")
    montre(a, "2 nouveaux inscrits placés automatiquement")
    parti(a)
    a.verifie(len(places("P3")) == len(avant) + 3 == _inscrits("P3"), "Tout le niveau devrait être placé.")
    a.toucher("Annuler", -1)
    montre(a, "2 élèves à placer")
    parti(a)
    a.verifie(len(places("P3")) == len(avant) + 1, "L'annulation devait retirer deux élèves.")


@scenario("glisser à la souris (RE5)", PAGE, QUI, ecrit=True, ordre=23)
def re5(a):
    base(a)
    qui = "KASENGA MBOMBO Grâce"
    ouvrir_niveau(a, "P1", qui)
    a_, b_ = [c for c, _ in classes("P1")]
    e = _eleve(qui)
    a.verifie(places("P1")[e] == a_, "Départ inattendu.")
    a.glisser(centre(ligne(a, qui)), centre(ligne(a, "MUKENDI MUKEBA Marie")))
    montre(a, f"{qui} transférée en 1ère primaire B", "Placé à la main")
    parti(a)
    a.verifie(places("P1")[e] == b_, "L'élève n'a pas changé de classe en base.")
    a.toucher("Annuler", -1)
    parti(a)
    a.attendre(lambda: places("P1")[e] == a_, "le retour dans sa classe", 20)
    a.verifie(mouvements("P1", "UNDO"), "L'annulation n'est pas tracée.")


@scenario("rééquilibrer en épargnant les élèves placés à la main (RE9)", PAGE, QUI, ecrit=True, ordre=24)
def re9(a):
    base(a)
    ouvrir_niveau(a, "HG-SCI-1", "Placé à la main")
    avant = places("HG-SCI-1")
    main = {_eleve(" ".join(n)) for n in jeu().A_LA_MAIN}
    a.toucher("Rééquilibrer")
    montre(a, "6 transferts suffisent")
    a.toucher("Appliquer les 6 transferts")
    montre(a, "Rééquilibrage : 6 transferts")
    parti(a)
    apres = places("HG-SCI-1")
    bouges = {e for e in avant if avant[e] != apres[e]}
    a.verifie(len(bouges) == 6 and not bouges & main, f"{len(bouges)} déplacés, dont à la main : {len(bouges & main)}")
    f, g = zip(*effectifs("HG-SCI-1"))
    a.verifie(max(f) - min(f) <= 1 and max(g) - min(g) <= 1, f"{f} {g}")
    a.toucher("Historique")
    montre(a, "Historique du niveau", "Rééquilibrage : 6 transferts", "MOKE Junior (direction)")


@scenario("un transfert fait ailleurs arrive tout seul (RE11, LI15)", PAGE, QUI, ecrit=True, ordre=25)
def re11(a):
    base(a)
    qui = "MWEPU MPUTU Ruth"
    a_, b_ = [c for c, _ in classes("P1")]
    ouvrir(a, LISTES, qui, **{"class": a_})
    code, _ = deplacer_ailleurs("P1", [(_eleve(qui), a_, b_)])
    a.verifie(code in (200, 201), f"Second poste : {code}")
    a.redemarrer()
    a.connexion(QUI)
    a.attendre(lambda: a.session()["attente"] == 0, "la synchronisation")
    ouvrir_niveau(a, "P1", qui)
    a.attendre(lambda: ligne(a, qui)[0] > ligne(a, "KASENGA MBOMBO Grâce")[0] + 200, "l'élève dans la colonne B")


def _fille_de_a():
    """Une fille encore en 1ère primaire A, et le nom que l'écran lui donne."""
    a_ = classes("P1")[0][0]
    e, famille, post, prenom = lire(
        "select student_id, student_last_name, student_middle_name, student_first_name from classroom_members "
        f"where classroom_id = '{a_}' and status = 'ACTIVE' and student_gender = 'FEMALE' order by student_last_name desc, student_id")[0]
    return e, f"{famille.upper()} {post.upper()} {prenom.title()}"


@scenario("hors ligne : le geste vaut aussitôt partout, puis part (RE16, TB13, DR3)", PAGE, QUI, ecrit=True, ordre=26)
def re16(a):
    base(a)
    e, qui = _fille_de_a()
    a_, b_ = [c for c, _ in classes("P1")]
    ouvrir_niveau(a, "P1", qui)
    hors_ligne(a)
    try:
        a.glisser(centre(ligne(a, qui)), centre(ligne(a, "MUKENDI MUKEBA Marie")))
        montre(a, "transférée en 1ère primaire B")
        a.verifie(places("P1")[e] == a_, "Le serveur ne devait rien savoir.")
        ouvrir(a, LISTES, qui, **{"class": b_})
        ouvrir(a, TABLEAU, "Tableau de bord des classes", recherche="p1b")
        montre(a, "Total · 1 classe")
        ouvrir_niveau(a, "P1", "en attente d'envoi")
    finally:
        a.relais.retablir()
    a.attendre(lambda: a.session()["attente"] == 0, "l'envoi au retour du réseau", 120)
    a.attendre(lambda: places("P1")[e] == b_, "le transfert en base", 30)


@scenario("réponse perdue, puis rejeu : un seul mouvement (RE17)", PAGE, QUI, ecrit=True, ordre=27)
def re17(a):
    base(a)
    e, qui = _fille_de_a()
    b_ = classes("P1")[1][0]
    ouvrir_niveau(a, "P1", qui)
    parti(a)
    avant = len(mouvements("P1", "TRANSFER"))
    depuis = a.relais.rang()
    a.relais.perdre_reponse("POST .*classroom-movements")
    a.glisser(centre(ligne(a, qui)), centre(ligne(a, "MUKENDI MUKEBA Marie")))
    # D'abord écrit en base, puis rejoué : sans cela on lirait la file avant que le geste y entre.
    a.attendre(lambda: places("P1")[e] == b_, "le transfert en base", 60)
    a.attendre(lambda: len(a.relais.passages("POST .*classroom-movements", depuis)) >= 2, "le rejeu", 180)
    parti(a, 60)
    ecrits = len(mouvements("P1", "TRANSFER")) - avant
    a.verifie(ecrits == 1, f"{ecrits} mouvements écrits au lieu d'un seul.")


@scenario("placé ailleurs entre-temps : il y reste, et l'app le dit (RE19)", PAGE, QUI, ecrit=True, ordre=28)
def re19(a):
    base(a)
    ouvrir_niveau(a, "P3", "2 élèves à placer")
    attente = [n for n in ("KABWE NGOY Merveille", "MAVINGA NTUMBA Daniel", "MAVINGA ILUNGA Emmanuel") if _eleve(n) not in places("P3")]
    premier = _eleve(attente[0])
    hors_ligne(a)
    try:
        a.toucher("Placer automatiquement")
        montre(a, "2 nouveaux inscrits placés automatiquement")
        a_, b_ = [c for c, _ in classes("P3")]
        vers = min((a_, b_), key=lambda c: Counter(places("P3").values())[c])
        autre = a_ if vers == b_ else b_
        for cible in (autre, vers):
            deplacer_ailleurs("P3", [(premier, places("P3").get(premier), cible)], "TRANSFER" if premier in places("P3") else "PLACEMENT")
        ailleurs = places("P3")[premier]
    finally:
        a.relais.retablir()
    a.attendre(lambda: a.session()["attente"] == 0, "l'envoi", 120)
    a.verifie(places("P3")[premier] == ailleurs, "Le geste de l'autre poste devait tenir.")
    a.verifie(len(places("P3")) == _inscrits("P3"), "Le second élève devait être placé.")


@scenario("un vieux transfert arrivé tard ne déplace rien (RE27)", PAGE, QUI, ecrit=True, ordre=29)
def re27(a):
    base(a)
    e = _eleve("KASENGA MBOMBO Grâce")
    a_, b_ = [c for c, _ in classes("P1")]
    deplacer_ailleurs("P1", [(e, a_, b_)])
    code, corps = deplacer_ailleurs("P1", [(e, b_, a_)], quand="2026-12-27T08:00:00.000Z")
    a.verifie(code in (200, 201) and corps["skipped"][0]["reason"] == "SUPERSEDED", f"{code} {corps}")
    a.verifie(places("P1")[e] == b_, "Le vieux geste a gagné.")


@scenario("deux gestes croisés au même instant (RE32)", PAGE, QUI, ecrit=True, ordre=30)
def re32(a):
    from concurrent.futures import ThreadPoolExecutor
    base(a)
    a_, b_ = [c for c, _ in classes("P1")]
    lieux = places("P1")
    nommes = {_eleve(n) for n in ("MUKENDI MUKEBA Marie", "KASENGA MBOMBO Grâce")}
    un = next(e for e, c in lieux.items() if c == a_ and e not in nommes)
    deux = next(e for e, c in lieux.items() if c == b_ and e not in nommes)
    t = maintenant()
    with ThreadPoolExecutor(2) as pool:
        codes = [r[0] for r in pool.map(lambda c: deplacer_ailleurs("P1", [c], quand=t), [(un, a_, b_), (deux, b_, a_)])]
    a.verifie(all(c in (200, 201) for c in codes), f"{codes}")
    faux = lire("select c.id from classrooms c where school_level_id = (select school_level_id from classrooms where id = '%s') and "
                "(total_count, female_count) <> (select count(*), count(*) filter (where student_gender = 'FEMALE') from classroom_members m "
                "where m.classroom_id = c.id and m.status = 'ACTIVE')" % a_)
    a.verifie(not faux, "Les compteurs ne suivent plus.")


@scenario("classe unique ouverte après les inscriptions (RE14)", PAGE, "temoin", ecrit=True, ordre=40)
def re14(a):
    base(a)
    qui = jeu().TEMOIN
    from scenarios.classes.gestes import niveau
    ouvrir(a, REPARTITION, "6 élèves à placer", level=niveau("P2", qui))
    a.toucher("Placer automatiquement")
    parti(a)
    a.verifie(len(places("P2", qui)) == 6, f"{len(places('P2', qui))} placés")
