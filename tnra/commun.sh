# Réglages partagés par preparer.sh et tnra.sh. Tout ce qui est propre au poste
# (mot de passe, base, captures avec des noms d'élèves) reste HORS du dépôt.
TNRA_DEPOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
TNRA_DONNEES=${TNRA_DONNEES:-$HOME/.local/share/eteelo-tnra}
TNRA_CACHE=${TNRA_CACHE:-$HOME/.cache/eteelo-tnra}
TNRA_CONFIG=${TNRA_CONFIG:-$HOME/.config/eteelo-tnra/config.env}

dire() { printf '\n\033[1m▸ %s\033[0m\n' "$*"; }
stop() { printf '\n\033[31m✗ %s\033[0m\n' "$*" >&2; exit 1; }

lire_config() {
  [ -f "$TNRA_CONFIG" ] || stop "Première fois sur ce poste ? Lancer d'abord : ./tnra/preparer.sh"
  # shellcheck disable=SC1090
  set -a; . "$TNRA_CONFIG"; set +a
  BASE_REF=${TNRA_BASE_REF:-schoolapp_tnra_ref}   # la copie de référence, jamais modifiée
  BASE_JEU=${TNRA_BASE_JEU:-schoolapp_tnra}       # recréée à chaque passage
  # Ces deux bases sont effacées puis refaites : jamais une vraie base.
  local b
  for b in "$BASE_REF" "$BASE_JEU"; do
    [[ $b =~ ^[a-z0-9_]*tnra[a-z0-9_]*$ && $b != "${TNRA_BASE_SOURCE:-}" ]] \
      || stop "Base « $b » refusée : son nom doit contenir « tnra » et différer de la source."
  done
  [ "$BASE_REF" != "$BASE_JEU" ] || stop "TNRA_BASE_REF et TNRA_BASE_JEU doivent différer."
}

sql() { docker exec -i "$TNRA_PG_CONTENEUR" psql -v ON_ERROR_STOP=1 -U "$TNRA_PG_USER" -d "${2:-postgres}" -Atqc "$1"; }

memoire_libre() { free -m | awk 'NR==2{print $7}'; }

exiger_memoire() {
  local libre; libre=$(memoire_libre)
  [ "$libre" -ge "$1" ] || stop "Mémoire insuffisante : $libre Mo libres, il en faut $1. Fermer un programme lourd (IntelliJ, des tests en cours…) puis relancer."
}

# Un terminal ouvert depuis une application snap fausse la compilation Linux.
environnement_flutter() {
  local v
  for v in $(compgen -e | grep '^SNAP'); do unset "$v"; done
  [ -d /usr/lib/llvm-18/bin ] && PATH=/usr/lib/llvm-18/bin:$PATH
  command -v flutter >/dev/null || PATH=$HOME/Dev/flutter/bin:$PATH
  command -v flutter >/dev/null || stop "Flutter introuvable."
  export PATH
}
