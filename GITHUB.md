# Mettre le projet sur GitHub et générer l'APK automatiquement

## 1. Créer le repo et pousser le code
Crée un repo vide sur github.com (ex. `arena-survivor`), puis dans le dossier du projet :
```
git init
git add .
git commit -m "Arena Survivor - first commit"
git branch -M main
git remote add origin https://github.com/TON_USER/arena-survivor.git
git push -u origin main
```

## 2. Générer l'APK
Le workflow `.github/workflows/build-apk.yml` se lance à chaque push sur `main`
(ou à la main : onglet **Actions → Build Android APK → Run workflow**).

Quand il est vert : ouvre le run → section **Artifacts** → télécharge `arena-survivor-apk`
(zip contenant `arena-survivor.apk`). Envoie l'APK sur ton téléphone et installe-le
(autorise "Installer des apps inconnues"). C'est un APK **debug** : parfait pour tester,
pas pour le Play Store.

## 3. APK en Release GitHub (lien de téléchargement public)
```
git tag v1.0
git push origin v1.0
```
Le workflow attache l'APK à une GitHub Release.

## 4. AAB pour Google Play (plus tard)
1. Dans Godot : Project → Install Android Build Template, puis commit le dossier `android/`.
2. Crée ta release keystore (voir PUBLISHING.md) et garde-la en sécurité.
3. Repo → Settings → Secrets and variables → Actions : ajoute
   - `ANDROID_KEYSTORE_BASE64` (= `base64 -w0 release.keystore`)
   - `ANDROID_KEY_ALIAS`
   - `ANDROID_KEYSTORE_PASSWORD`
4. Actions → **Build Android AAB (Play Store)** → Run workflow → télécharge l'artifact `.aab`.

## Avant de publier
- Change `package/unique_name` dans `export_presets.cfg` (`com.example.arenasurvivor` → ton propre id).
- Ne commit JAMAIS ton keystore (déjà dans `.gitignore`).
- Si le workflow se plaint d'une version de build-tools/NDK, adapte la ligne `sdkmanager` selon le message d'erreur.
- Le workflow APK est basé sur la doc Godot, mais je n'ai pas pu le lancer sur GitHub moi-même : le premier run peut demander un petit ajustement.
