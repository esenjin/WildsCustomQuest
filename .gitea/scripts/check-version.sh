#!/usr/bin/env bash
#
# Vérifie que APP_VERSION, affichée sur le site, correspond au tag en cours de publication.
set -euo pipefail

tag="${GITHUB_REF_NAME:?}"
version="$(sed -nE "s/^define\('APP_VERSION',[[:space:]]*'([^']+)'\).*/\1/p" partage/config.php)"

[[ "$version" == "${tag#v}" ]] || {
    echo "APP_VERSION vaut '${version}' dans partage/config.php, le tag est '${tag}'." >&2
    exit 1
}
