#!/usr/bin/env bash
# Prépare rclone et écrit la destination (DEST) dans $GITHUB_ENV.
#   RCLONE_CONF_LIMITE : accès LIMITÉ aux fichiers créés par la sauvegarde (recommandé)
#   TOKEN / FID        : ancien accès à TOUT le Drive, utilisé seulement si le premier manque
set -euo pipefail
mkdir -p ~/.config/rclone
CONF=~/.config/rclone/rclone.conf
( umask 077; : > "$CONF" )

if [ -n "${RCLONE_CONF_LIMITE:-}" ]; then
  printf '%s\n' "$RCLONE_CONF_LIMITE" | tr -d '\r' > "$CONF"
  if ! grep -qE '^\[foodtracker\]$' "$CONF" || ! grep -qE '^scope *= *drive\.file$' "$CONF"; then
    echo "::error::GDRIVE_RCLONE_CONF invalide (attendu : section [foodtracker] avec scope = drive.file)."
    exit 1
  fi
  echo "Accès Drive : limité aux fichiers de sauvegarde ✔"
  # Dossier créé par rclone lui-même : avec drive.file, il ne voit pas ceux créés à la main.
  echo "DEST=foodtracker:Sauvegardes TADAM3D-FoodTracker" >> "$GITHUB_ENV"
  exit 0
fi

echo "::warning::Accès à TOUT le Drive encore utilisé — voir docs/SAUVEGARDE-DRIVE.md (GDRIVE_RCLONE_CONF)."
FID="${FID:-}"
FID="${FID##*/folders/}"; FID="${FID%%\?*}"; FID="$(printf '%s' "$FID" | tr -d '[:space:]')"
{
  echo "[gdrive]"
  echo "type = drive"
  echo "scope = drive"
  echo "token = ${TOKEN}"
  if [ -n "$FID" ]; then echo "root_folder_id = ${FID}"; fi
} > "$CONF"
if [ -n "$FID" ]; then echo "DEST=gdrive:" >> "$GITHUB_ENV"
else echo "DEST=gdrive:Sauvegardes Food-Tracker" >> "$GITHUB_ENV"; fi
