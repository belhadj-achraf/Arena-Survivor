# Publier Arena Survivor (Android + iOS)

## Avant tout
- Utilise la **dernière version stable de Godot 4.x** (pas 4.3) : Google Play exige `targetSdk 36` pour les nouvelles apps (depuis le 31/08/2026) et Godot 4.7 l'utilise par défaut.
- Change le **nom** et l'**icône** (`icon.svg`) : ne garde pas de nom/asset proche de Brotato. Remplace aussi les formes par tes propres assets.
- Prépare : politique de confidentialité (URL), captures d'écran, description, icône 512x512, bannière 1024x500 (Play).

## Android (Google Play)
1. SDK : Android Studio + `platforms;android-36`, `build-tools;36.x`, JDK 17. Renseigne les chemins dans Editor Settings → Export → Android.
2. Project → Install Android Build Template.
3. Crée une **release keystore** (GARDE-LA en sécurité, sans elle tu ne peux plus mettre à jour) :
   `keytool -v -genkey -keystore release.keystore -alias monalias -keyalg RSA -keysize 2048 -validity 10000`
4. Export preset Android : Use Gradle Build ON, Export Format = **AAB**, Target SDK 36, Package unique (ex. `com.tonnom.arenasurvivor`), keystore release, version code +1 à chaque upload.
5. Play Console (25 $ une fois) → Créer l'app → upload du .aab → Data safety, Content rating, Target audience.
6. Compte personnel créé après 13/11/2023 : closed test avec **12 testeurs pendant 14 jours** avant la production.

## iOS (App Store)
1. Il faut un **Mac avec Xcode 26+** et un compte Apple Developer Program (payant, annuel).
2. Godot → Project → Export → iOS : Bundle Identifier, Team ID, icônes, mode Release. Export → dossier Xcode.
3. Ouvre le projet dans Xcode → Signing → Product → Archive → Distribute → App Store Connect.
4. App Store Connect : fiche, captures, âge, confidentialité → TestFlight → Soumettre à la review.
