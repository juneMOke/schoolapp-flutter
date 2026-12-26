"""Les scénarios du TNRA : une fonction décorée = un parcours."""
import re
from dataclasses import dataclass
from typing import Callable

SCENARIOS = []


@dataclass
class Scenario:
    nom: str
    module: str
    page: str
    ecole: str
    ecrit: bool
    ordre: int
    jouer: Callable
    cle: str


def scenario(nom, page, ecole, ecrit=False, ordre=50):
    """`ecole` : le compte, « etapes » ou « mixte » (TNRA_<NOM>_EMAIL dans
    config.env). Le module est le nom du dossier. `ecrit` : le parcours
    modifie la base ; il passe après tous ceux qui ne font que lire."""
    def deco(f):
        module = f.__module__.split(".")[1]
        cle = re.sub(r"\W+", "-", f"{module}-{f.__name__}-{ecole}")
        SCENARIOS.append(Scenario(nom, module, page, ecole, ecrit, ordre, f, cle))
        return f
    return deco
