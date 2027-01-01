"""Les gestes qui changent la base : noter, clôturer, rouvrir, dispenser.

Ils se suivent dans chaque école : chacun part de ce que le précédent a laissé,
et relit la base pour ne pas croire l'écran sur parole."""
import re

from scenarios import scenario

NOTE = "61"


def _onglet_cloture(a):
    a.aller("tableau", vue="cloture")
    a.voit(re.compile(r"^Clôturer l.Étape"))


@scenario("une note saisie arrive sur le serveur", "saisie", "etapes", ecrit=True, ordre=60)
def noter(a):
    a.aller("saisie")
    a.attendre(lambda: "eleve=" in a.adresse(), "une classe ouverte d'office")
    a.voit(re.compile(r"^Classe "))
    debut = a.base("select now()")
    a.taper(NOTE, champ=0)
    # La note ne s'enregistre qu'en quittant la case.
    a.toucher_point(932, 1070)
    a.attendre(
        lambda: a.base("select count(*) from cote_saisie where valeur = " + NOTE
                       + f" and server_updated_at > '{debut}'") == "1",
        f"la note {NOTE} dans la base", 60)


@scenario("clôturer l'étape en cours fige les notes et les rangs", "cloture", "etapes", ecrit=True, ordre=70)
def cloturer(a):
    _onglet_cloture(a)
    a.voit("Clôturer l’Étape 2")
    a.toucher("Clôturer É2", n=-1)
    a.toucher("Je clôture quand même")
    a.toucher("Clôturer É2", n=-1)
    # Une classe après l'autre : 1 min 43 s déjà vues, machine chargée.
    a.voit("É2 est clôturée", 300)
    a.voit("Rouvrir É2")
    a.voit("Rangs définitifs")
    a.verifie(
        a.base("select statut || ' ' || (scellees = classes) || ' ' || refusees from resultats_cloture_taches "
               "order by created_at desc limit 1") == "TERMINEE true 0",
        "La base ne dit pas toutes les classes scellées.")


@scenario("une étape pas commencée n'est jamais dite prête", "cloture", "etapes", ecrit=True, ordre=71)
def etape_a_venir(a):
    _onglet_cloture(a)
    a.voit("Clôturer l’Étape 3")
    a.voit(re.compile(r"pas encore commencé"))
    a.ne_voit_pas(r"toutes prêtes|19 / 19|^100\s*%")
    a.voit("À venir")
    a.aller("tableau")
    a.voit("À venir")
    a.ne_voit_pas(r"toutes prêtes|/ 0\b")


@scenario("une étape clôturée se lit « Clôturée » en Saisie", "saisie", "etapes", ecrit=True, ordre=72)
def verrou(a):
    a.aller("saisie")
    a.attendre(lambda: "eleve=" in a.adresse(), "une classe ouverte d'office")
    a.voit(re.compile(r"^Classe .*Étape 3"))
    a.attendre(lambda: sum(t == "Clôturée" for t in a.textes()) >= 2, "les étapes 1 et 2 « Clôturée »")


@scenario("rouvrir l'étape la rend de nouveau à clôturer", "cloture", "etapes", ecrit=True, ordre=80)
def rouvrir(a):
    _onglet_cloture(a)
    a.toucher("Rouvrir É2", n=-1)
    a.taper("Essai du TNRA", champ=0)
    a.toucher("Rouvrir É2", n=-1)
    # Lent côté serveur : l'écran doit attendre, puis dire vrai.
    a.voit("Clôturer l’Étape 2", 90)
    a.voit("Rouvrir É1")
    a.aucune_erreur()


@scenario("un cours déclaré sans examen retrouve son examen", "cloture", "mixte", ecrit=True, ordre=90)
def remettre_examen(a):
    def declaration():
        return a.base("select sans_examen from cours_sans_examen order by created_at desc limit 1")

    a.aller("tableau", vue="cloture")
    a.voit("Clôture des périodes")
    a.charge()
    # L'examen ne se juge qu'une fois les périodes du trimestre closes. Le premier
    # bouton est celui du bandeau, le deuxième celui du premier cycle.
    a.toucher("Clôturer P2", n=1)
    a.toucher("Je clôture quand même")
    a.toucher("Clôturer P2", n=-1)
    a.voit("P2 est clôturée", 400)  # 195 s déjà vues, machine chargée
    a.voit(re.compile(r"pas être clôturées? : examen sans aucune note"))

    a.toucher("Sans examen", n=0)
    cours = a.voit(re.compile(r" sans examen$")).removesuffix(" sans examen")
    a.taper("Essai du TNRA", champ=0)
    a.toucher("Déclarer sans examen", n=-1)
    a.voit(f"{cours} est déclaré sans examen.")
    a.voit("Cours déclarés sans examen")
    a.verifie(declaration() == "t", "La base ne dit pas le cours sans examen.")

    # Le message de réussite recouvre le bas de la page, bouton compris.
    a.ne_voit_plus("est déclaré sans examen")
    a.toucher("Remettre l’examen", n=0)
    a.voit(f"Remettre l’examen de {cours}")
    a.toucher("Remettre l’examen", n=-1)
    a.voit(f"L’examen de {cours} compte de nouveau.")
    a.ne_voit_plus("Cours déclarés sans examen")
    a.verifie(declaration() == "f", "La base dit encore le cours sans examen.")
