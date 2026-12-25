"""Les scénarios du TNRA : une fonction décorée = un parcours."""
import re
from dataclasses import dataclass
from typing import Callable

SCENARIOS = []


@dataclass
class Scenario:
    nom: str
    page: str
    ecole: str
    ecrit: bool
    ordre: int
    jouer: Callable
    cle: str


def scenario(nom, page, ecole, ecrit=False, ordre=50):
    """`ecole` : « etapes » ou « mixte » (voir config.env). `ecrit` : le parcours
    modifie la base ; il passe après tous ceux qui ne font que lire."""
    def deco(f):
        cle = re.sub(r"\W+", "-", f"{f.__module__.split('.')[-1]}-{f.__name__}-{ecole}")
        SCENARIOS.append(Scenario(nom, page, ecole, ecrit, ordre, f, cle))
        return f
    return deco
