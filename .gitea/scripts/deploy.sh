#!/usr/bin/env bash
#
# Envoie par FTP le ZIP de la release TAG.
#
# Le deploy.yml de ci-common ne convient pas ici : il remplace des dossiers entiers, alors que
# partage/ mélange le code et les données (comptes, journaux, quêtes). Cet envoi écrase les
# fichiers de la release et ne supprime jamais rien sur le serveur : un fichier retiré du
# projet est à supprimer à la main.
set -euo pipefail

: "${MODE:?}" "${TAG:?}" "${RELEASES_URL:?}"
: "${FTP_HOST:?Secret HOST manquant}" "${FTP_USERNAME:?Secret USERNAME manquant}" "${FTP_PASSWORD:?Secret PASSWORD manquant}"
APP_NAME=mh-wilds-qp
FTP_DIR="${FTP_DIR:-cila.camelia-studio.org/mh-wilds-qp}"
SITE_URL="${SITE_URL:-https://cila.camelia-studio.org/mh-wilds-qp}"

[[ "$TAG" =~ ^v?[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$ ]] || { echo "Tag invalide : '${TAG}'." >&2; exit 2; }
case "$MODE" in
    dry-run) options='--dry-run' ;;
    deploy) options='' ;;
    *) echo "Mode inconnu : '${MODE}'." >&2; exit 2 ;;
esac

apt-get update -qq
apt-get install -y --no-install-recommends ca-certificates curl jq lftp unzip > /dev/null

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
curl -fsSL --retry 3 -o "$work/release.zip" "${RELEASES_URL}/${TAG}/${APP_NAME}-${TAG}.zip"
unzip -q "$work/release.zip" -d "$work"
source_dir="$work/$APP_NAME"
[[ -f "$source_dir/index.html" && -f "$source_dir/partage/config.php" ]] || { echo "Archive incomplète." >&2; exit 1; }

# L'exclusion protège les données du serveur, même si l'une d'elles était versionnée par erreur.
# --transfer-all : lftp ignorerait sinon un fichier de même taille plus récent sur le serveur,
# par exemple config.php en revenant de la 2.3.6 à la 2.3.5.
# Le mot de passe passe par l'environnement, pour ne pas apparaître dans les processus.
echo "== ${MODE} de ${TAG} vers ${FTP_DIR}"
LFTP_PASSWORD="$FTP_PASSWORD" lftp --env-password -u "$FTP_USERNAME" "$FTP_HOST" <<EOF
set cmd:fail-exit yes
set ftp:ssl-allow no
set dns:order "inet inet6"
set net:timeout 30
set net:max-retries 3
set net:reconnect-interval-base 5
cd "$FTP_DIR"
mirror -R $options --transfer-all --verbose --no-perms --parallel=10 --exclude "^partage/(base/|[^/]*[.]json)" "$source_dir" .
EOF

if [[ "$MODE" == dry-run ]]; then
    echo "Passage à blanc terminé, rien n'a été modifié."
    exit 0
fi

# Plusieurs essais : OPcache peut servir l'ancien code pendant quelques secondes.
online=''
for _ in 1 2 3 4 5 6; do
    online="$(curl -fsS --max-time 60 "$SITE_URL/partage/api.php?action=version" | jq -r .version || true)"
    [[ "$online" != "${TAG#v}" ]] || break
    sleep 5
done
[[ "$online" == "${TAG#v}" ]] || { echo "Le site annonce la version '${online}' au lieu de '${TAG#v}'." >&2; exit 1; }
curl -fsS --max-time 60 -o /dev/null "$SITE_URL/"
echo "Version ${TAG} en ligne."
