# 💾 Sauvegarde automatique du code vers Google Drive

Le workflow [`.github/workflows/backup-drive.yml`](../.github/workflows/backup-drive.yml)
archive tout le projet et l'envoie dans **votre** Google Drive **à chaque push sur `main`**,
**chaque lundi**, et **à la demande**. Il utilise [rclone](https://rclone.org) (open-source)
connecté à **votre propre compte Google** (OAuth) : les fichiers vous appartiennent, dans
votre Drive, **aucun partage à configurer**.

> ⚠️ Vous seul manipulez les accès : ils sont collés dans les *Secrets* GitHub (chiffrés).

## Configuration (une seule fois, ~15 min)

La sauvegarde n'a accès **qu'aux fichiers qu'elle crée elle-même**, pas au reste de votre
Drive (autorisation Google `drive.file`).

### 1. Créer votre accès Google
Sur [console.cloud.google.com](https://console.cloud.google.com) :
1. Créez un projet, ex. **Sauvegardes TADAM3D**.
2. **API et services → Bibliothèque** → **Google Drive API** → **Activer**.
3. **Google Auth Platform** (écran de consentement) : type **Externe**, nom libre, votre email.
   Dans **Branding**, page d'accueil `https://food-tracker-gilt-three.vercel.app` et règles de
   confidentialité `https://food-tracker-gilt-three.vercel.app/confidentialite` (pas de logo).
   Puis **Audience → Publier l'application** (sinon l'accès expire au bout de 7 jours).
4. **Clients → Créer un client** → type **Application de bureau** → notez l'**ID client** et le
   **code secret**.

### 2. Autoriser l'accès limité
Dans le Terminal (rclone requis : `brew install rclone`) :
```bash
~/Developpement/TADAM3D-FoodTracker/scripts/autoriser-drive-limite.sh
```
La configuration obtenue est copiée dans le presse-papiers.

### 3. Ajouter le secret sur GitHub
`github.com/Snakelori/food-tracker` → **Settings → Secrets and variables → Actions → New
repository secret** : nom `GDRIVE_RCLONE_CONF`, valeur : **coller** (Cmd+V).

### 4. Tester
Onglet **Actions** → **Sauvegarde vers Google Drive** → **Run workflow**. Le dossier
**Sauvegardes TADAM3D-FoodTracker** apparaît à la racine du Drive. Laissez-le à la racine et
ne le renommez pas (sinon un nouveau serait créé).

### 5. Supprimer l'ancien accès complet
Une fois le test réussi : supprimez les secrets `GDRIVE_RCLONE_TOKEN` et `GDRIVE_FOLDER_ID`,
puis retirez **rclone** dans [les accès de votre compte Google](https://myaccount.google.com/connections).
Tant que `GDRIVE_RCLONE_CONF` n'existe pas, l'ancien accès continue d'être utilisé.

## Bon à savoir
- Tant que les secrets ne sont pas configurés, le workflow s'exécute **sans erreur** mais
  saute l'envoi (avertissement dans le log).
- Les archives portent la **date du jour** ; le cron du lundi garde un instantané hebdomadaire.

---

# 🗄️ Sauvegarde automatique de la BASE DE DONNÉES

Le workflow [`.github/workflows/db-backup-drive.yml`](../.github/workflows/db-backup-drive.yml)
fait un **`pg_dump`** de votre base Supabase **chaque jour** (02:00 UTC) et l'envoie sur
votre Drive (sous-dossier `base-de-donnees/`, à côté des sauvegardes du code).

## Configuration (une seule fois)

### 1. Récupérer la chaîne de connexion
1. Dans votre projet Supabase → **Settings → Database → Connection string**.
2. Choisissez l'onglet **Session pooler** (ou **Direct connection**) — **PAS** « Transaction pooler »
   (incompatible avec `pg_dump`).
3. Format **URI** : copiez la ligne `postgresql://postgres.[...]:[YOUR-PASSWORD]@...:5432/postgres`.
4. Remplacez `[YOUR-PASSWORD]` par le **mot de passe de votre base**
   *(oublié ? Settings → Database → Reset database password)*.

### 2. Ajouter le secret sur GitHub
**Settings → Secrets and variables → Actions → New repository secret** :

| Nom du secret       | Valeur                                   |
|---------------------|------------------------------------------|
| `SUPABASE_DB_URL`   | La chaîne de connexion complète (étape 1) |

*(L'accès Google Drive configuré plus haut est réutilisé pour l'envoi.)*

### 3. Tester
- Onglet **Actions** → **Sauvegarde base de données vers Drive** → **Run workflow**.
- Après ~1 min, `food-db-AAAA-MM-JJ.sql.gz.cms` (chiffré) apparaît dans `base-de-donnees/` sur le Drive. ✅

## Chiffrement 🔒
Chaque dump est chiffré **avant** de quitter GitHub, avec la clé publique
`.github/cle-publique-sauvegardes.pem`. Seule la **clé privée** peut le relire :

`~/.config/foodtracker/cle-privee-sauvegardes.pem` (sur le Mac, hors du dossier synchronisé Drive)

> ⚠️ **Sans cette clé, les sauvegardes sont définitivement illisibles.** Gardez-en une copie
> ailleurs que sur le Mac (gestionnaire de mots de passe), mais **jamais** sur Google Drive ni GitHub.

## Restaurer (en cas de besoin)
Le fichier déchiffré arrive dans *Téléchargements* (supprimez-le après usage) :
```bash
scripts/dechiffrer-sauvegarde.sh food-db-AAAA-MM-JJ.sql.gz.cms
cd ~/Downloads
gunzip food-db-AAAA-MM-JJ.sql.gz
psql "VOTRE_CHAINE_DE_CONNEXION" -f food-db-AAAA-MM-JJ.sql
```

## Bon à savoir
- Sauvegarde le **schéma `public`** (vos données : repas, produits, notes, etc.).
- **Non inclus** : les fichiers **audio** des notes (stockés dans Supabase Storage) et les
  **comptes** (gérés par Supabase Auth). Pour les données applicatives courantes, c'est couvert.
- Pour une copie ponctuelle « à la main », l'export *Réglages → 💾 Sauvegarde de mes données*
  (JSON) reste disponible dans l'app.
