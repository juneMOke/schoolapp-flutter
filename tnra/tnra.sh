#!/usr/bin/env bash
# Rejoue les parcours réels de l'application (TNRA).
#   ./tnra/tnra.sh                 tout
#   ./tnra/tnra.sh saisie          une page (ou un mot du nom d'un scénario)
#   ./tnra/tnra.sh --module=resultats   un seul module (dossier de scenarios/)
#   ./tnra/tnra.sh --lecture       sans les scénarios qui écrivent
#   ./tnra/tnra.sh --ecriture      seulement ceux qui écrivent
#   ./tnra/tnra.sh --liste         la liste des scénarios
#   ./tnra/tnra.sh --explorer      ouvre la scène et attend (pour écrire un scénario)
#   ./tnra/tnra.sh --accepter      les captures du dernier passage font référence
set -euo pipefail
. "$(dirname "$0")/commun.sh"
export TNRA_DONNEES TNRA_CACHE PYTHONDONTWRITEBYTECODE=1

case " $* " in *" --liste "*|*" --accepter "*) exec python3 "$TNRA_DEPOT/tnra/moteur.py" "$@" ;; esac

lire_config
regler_horloge
[ -f "$TNRA_DONNEES/serveur.jar" ] || stop "Lancer d'abord : ./tnra/preparer.sh"
export TNRA_PORT=${TNRA_PORT:-8798} TNRA_PORT_SERVEUR=${TNRA_PORT_SERVEUR:-8090}
# Un port de relais (TNRA_PORT_RELAIS, facultatif) : l'application passe alors
# par lui, et un scénario peut couper le réseau (tnra/relais.py).
export TNRA_PORT_RELAIS=${TNRA_PORT_RELAIS:-}
PORT_API=${TNRA_PORT_RELAIS:-$TNRA_PORT_SERVEUR}
for p in "$TNRA_PORT" "$TNRA_PORT_SERVEUR" $TNRA_PORT_RELAIS; do
  ! ss -ltnH "sport = :$p" | grep -q . || stop "Le port $p est déjà pris : un autre TNRA tourne ?"
done
exiger_memoire 6000

PID_SERVEUR=; TEMP=$(mktemp -d)
menage() {
  # Le groupe de l'application, et lui seul (trousseau et bus compris).
  [ -s "$TEMP/groupe" ] && kill -TERM -- "-$(cat "$TEMP/groupe")" 2>/dev/null
  [ -n "$PID_SERVEUR" ] && kill "$PID_SERVEUR" 2>/dev/null
  wait 2>/dev/null
  rm -rf "$TEMP"
}
trap menage EXIT
trap 'exit 130' INT TERM

dire "1/4 Application"
# Une copie à part : compiler ici ne gêne ni l'application ouverte, ni le dépôt.
APPLI=$TNRA_CACHE/appli
mkdir -p "$APPLI"
rsync -a --delete --exclude=/build --exclude=/.dart_tool --exclude=/.git \
  --exclude=/linux/flutter/ephemeral --exclude=/.flutter-plugins-dependencies "$TNRA_DEPOT/" "$APPLI/"
empreinte=$(cd "$APPLI" && find lib tnra/app linux assets pubspec.lock -type f ! -path '*/ephemeral/*' -print0 | sort -z | xargs -0 sha256sum | sha256sum)
empreinte="$empreinte $PORT_API"
if [ "$empreinte" != "$(cat "$TNRA_CACHE/appli.empreinte" 2>/dev/null)" ]; then
  echo "Le code a changé : compilation (quelques minutes)…"
  (environnement_flutter; cd "$APPLI"; flutter pub get >/dev/null
   flutter build linux --debug -t tnra/app/tnra_main.dart \
     --dart-define=API_BASE_URL="http://localhost:$PORT_API") > "$TNRA_CACHE/compilation.log" 2>&1 \
    || { tail -20 "$TNRA_CACHE/compilation.log"; stop "La compilation a échoué ($TNRA_CACHE/compilation.log)."; }
  echo "$empreinte" > "$TNRA_CACHE/appli.empreinte"
else echo "Déjà compilée."; fi

dire "2/4 Base remise à neuf"
sql "DROP DATABASE IF EXISTS $BASE_JEU WITH (FORCE)"
sql "CREATE DATABASE $BASE_JEU TEMPLATE $BASE_REF"

dire "3/4 Serveur ($(cat "$TNRA_DONNEES/serveur.txt"))"
(
  while IFS= read -r l; do k=${l%%=*}; [[ $l == *=* && $k =~ ^[A-Z_]+$ ]] && export "$k=${l#*=}"; done < "$TNRA_BACK_ENV"
  export POSTGRES_DB=$BASE_JEU POSTGRES_PORT=${TNRA_PG_PORT:-5432}
  export DB_URL="jdbc:postgresql://localhost:$POSTGRES_PORT/$BASE_JEU"
  # Aucun envoi réel : ni WhatsApp, ni SMS, ni notification aux parents.
  export WHATSAPP_PROVIDER=noop TWILIO_ACCOUNT_SID= TWILIO_AUTH_TOKEN= TWILIO_FROM_NUMBER=
  export PARENT_PUSH_VAPID_PUBLIC_KEY= PARENT_PUSH_VAPID_PRIVATE_KEY= ANNOUNCEMENTS_SCHEDULER_ENABLED=false
  export SPRING_PROFILES_ACTIVE=dev SPRING_FLYWAY_OUT_OF_ORDER=true SERVER_PORT=$TNRA_PORT_SERVEUR
  # Un passage change de personne plus de cinq fois par minute.
  export APP_AUTH_RATELIMIT_LOGIN_PERIP_CAPACITY=500 APP_AUTH_RATELIMIT_LOGIN_PEREMAIL_CAPACITY=500
  sous_horloge java -Xmx1200m -XX:TieredStopAtLevel=1 -Duser.timezone=UTC -jar "$TNRA_DONNEES/serveur.jar"
) > "$TNRA_CACHE/serveur.log" 2>&1 &
PID_SERVEUR=$!
for _ in $(seq 300); do  # machine chargée : 150 s déjà vues
  curl -sf -m 3 "localhost:$TNRA_PORT_SERVEUR/actuator/health" >/dev/null && break
  kill -0 $PID_SERVEUR 2>/dev/null || { tail -15 "$TNRA_CACHE/serveur.log"; stop "Le serveur s'est arrêté."; }
  sleep 1
done
curl -sf -m 3 "localhost:$TNRA_PORT_SERVEUR/actuator/health" >/dev/null || stop "Le serveur ne répond pas ($TNRA_CACHE/serveur.log)."

dire "4/4 Scénarios"
# Installation neuve, avec son trousseau à elle : rien ne vient d'un passage
# précédent, et les mots de passe du poste ne sont pas touchés.
# Dans un script : un scénario peut fermer l'application et la rouvrir avec ses
# données (`appli.redemarrer()`).
export TNRA_LANCER=$TEMP/lancer.sh TNRA_GROUPE=$TEMP/groupe TNRA_TEMP=$TEMP
cat > "$TNRA_LANCER" <<FIN
#!/usr/bin/env bash
# « installation » (écrit par appli.installer) : une autre version, d'autres données.
APPLI_VUE=$APPLI/build/linux/x64/debug/bundle/school_app_flutter
export XDG_DATA_HOME=$TEMP
[ -f $TEMP/installation ] && . $TEMP/installation
export TNRA_PRECHARGE=${TNRA_DATE:+$TNRA_HORLOGE/horloge.so}
# La tablette est à Kinshasa ; le poste, lui, change d'heure en été.
export TZ=Africa/Kinshasa
exec setsid dbus-run-session -- bash -c '
  ps -o pgid= \$\$ | tr -d " " > "$TEMP/groupe"
  eval "\$(printf tnra | gnome-keyring-daemon --unlock --components=secrets 2>/dev/null)"
  export LD_PRELOAD=\$TNRA_PRECHARGE
  exec "\$1"' _ "\$APPLI_VUE" >> "$TNRA_CACHE/appli.log" 2>&1
FIN
: > "$TNRA_CACHE/appli.log"
bash "$TNRA_LANCER" &
export TNRA_BASE=$BASE_JEU
# Sur une seule ligne : bash ne relit plus ce fichier, on peut le modifier
# pendant un passage.
python3 "$TNRA_DEPOT/tnra/moteur.py" "$@"; exit $?
