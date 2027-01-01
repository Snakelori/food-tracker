#!/usr/bin/env bash
# Autorise la sauvegarde à accéder UNIQUEMENT à ses propres fichiers sur Google Drive,
# puis copie la configuration dans le presse-papiers (secret GitHub GDRIVE_RCLONE_CONF).
# Rien n'est affiché ni conservé sur le Mac.
set -euo pipefail
read -r  -p "ID client Google : " CID
read -rs -p "Code secret du client (invisible) : " CSEC; echo
[ -n "$CID" ] && [ -n "$CSEC" ] || { echo "ID et code secret obligatoires."; exit 1; }
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
export RCLONE_CONFIG="$TMP/rclone.conf"
echo "→ Le navigateur s'ouvre : choisissez votre compte Google puis autorisez."
rclone config create foodtracker drive client_id="$CID" client_secret="$CSEC" scope=drive.file >/dev/null
grep -q '^token' "$RCLONE_CONFIG" || { echo "❌ Autorisation non obtenue."; exit 1; }
rclone lsd foodtracker: >/dev/null || { echo "❌ Le Drive ne répond pas avec cet accès."; exit 1; }
pbcopy < "$RCLONE_CONFIG"
echo "✅ Accès limité obtenu. Collez maintenant (Cmd+V) dans le secret GitHub GDRIVE_RCLONE_CONF."
