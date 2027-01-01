#!/usr/bin/env bash
# Déchiffre une sauvegarde de la base (food-db-AAAA-MM-JJ.sql.gz.cms) → .sql.gz
#   scripts/dechiffrer-sauvegarde.sh <fichier.cms> [dossier de sortie]
set -euo pipefail
SRC="${1:?Indiquez le fichier .cms à déchiffrer}"
OUT_DIR="${2:-$HOME/Downloads}"
KEY="${CLE_SAUVEGARDES:-$HOME/.config/foodtracker/cle-privee-sauvegardes.pem}"
[ -f "$KEY" ] || { echo "Clé privée introuvable : $KEY"; exit 1; }
OUT="$OUT_DIR/$(basename "${SRC%.cms}")"
[ -e "$OUT" ] && { echo "Existe déjà, rien n'est écrasé : $OUT"; exit 1; }
umask 077
if /usr/bin/openssl cms -decrypt -binary -inform DER -in "$SRC" -inkey "$KEY" -out "$OUT" && gzip -t "$OUT"; then
  echo "✅ Sauvegarde déchiffrée et intacte : $OUT"
else
  rm -f "$OUT"; echo "❌ Échec : mauvaise clé ou fichier abîmé."; exit 1
fi
