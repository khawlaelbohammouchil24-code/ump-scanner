<p align="center">
  <img src="assets/images/ump_logo.png" alt="Logo UMP Scanner" width="120">
</p>

<h1 align="center">UMP Scanner</h1>

<p align="center"><strong>Gestion des présences universitaires par QR Code et géolocalisation</strong></p>

<p align="center">
  Flutter · Dart · Firebase Authentication · Cloud Firestore · Cloud Functions
</p>

<p align="center">
  Université Mohammed Premier — Informatique appliquée, S5<br>
  Module : Développement mobile — Année universitaire 2026–2027
</p>

## Sommaire

- [Présentation](#présentation)
- [Fonctionnalités](#fonctionnalités)
- [Captures d'écran](#captures-décran)
- [Architecture technique](#architecture-technique)
- [Installation](#installation)
- [Démonstration sur deux téléphones](#démonstration-sur-deux-téléphones)
- [Tests et validation](#tests-et-validation)
- [Équipe et contributions](#équipe-et-contributions)

## Présentation

UMP Scanner est une application mobile destinée à simplifier et à digitaliser le suivi des présences à l'université. L'enseignant ouvre une séance et présente un QR Code temporaire. L'étudiant s'authentifie, scanne le code avec la caméra de son téléphone et transmet sa position GPS. Le backend vérifie les conditions de validation et enregistre la présence dans la base de données.

L'application intégrée est fonctionnelle selon l'équipe. Elle dispose d'un mode de démonstration local gratuit, sans abonnement Firebase Blaze, qui permet à deux téléphones Android de communiquer avec le même backend sur un réseau privé.

## Fonctionnalités

| Espace enseignant | Espace étudiant |
| --- | --- |
| Authentification sécurisée | Authentification et activation du profil |
| Gestion des cours et des groupes autorisés | Consultation des cours disponibles |
| Création et clôture des séances | Scan du QR Code de présence |
| Configuration du rayon GPS et de la durée | Vérification de la géolocalisation |
| Génération d'un QR Code renouvelé toutes les 15 secondes | Confirmation et consultation des présences |
| Consultation des présences et historique | Modification du nom du profil |
| Export de la liste des présences en PDF | Déconnexion |

Le rôle est vérifié côté serveur ; le choix « Étudiant » ou « Enseignant » à l'accueil ne suffit pas à obtenir des droits. La validation tient compte du groupe, de la séance, de l'expiration du QR Code, de la distance, de la précision GPS et des doublons. La géolocalisation fournie par un appareil reste susceptible d'être falsifiée.

## Captures d'écran

Les captures de la version Android corrigée seront ajoutées ici après récupération des images de l'équipe. Les captures doivent montrer les interfaces réellement exécutées et utiliser uniquement des comptes et données fictifs.

<!-- Une fois les fichiers PNG ajoutés dans docs/screenshots/, remplacer le tableau ci-dessous par les images correspondantes :
| Accueil | Choix du profil | Connexion |
| --- | --- | --- |
| <img src="docs/screenshots/01-accueil.png" width="240" alt="Accueil"> | <img src="docs/screenshots/02-role.png" width="240" alt="Choix du profil"> | <img src="docs/screenshots/03-connexion.png" width="240" alt="Connexion"> |
| Tableau de bord enseignant | QR de présence | Tableau de bord étudiant |
| <img src="docs/screenshots/04-enseignant.png" width="240" alt="Tableau de bord enseignant"> | <img src="docs/screenshots/05-qr.png" width="240" alt="QR de présence"> | <img src="docs/screenshots/06-etudiant.png" width="240" alt="Tableau de bord étudiant"> |
| Scan QR | Historique étudiant | Liste des présences |
| <img src="docs/screenshots/07-scan.png" width="240" alt="Scan QR"> | <img src="docs/screenshots/08-historique.png" width="240" alt="Historique étudiant"> | <img src="docs/screenshots/09-presences.png" width="240" alt="Liste des présences"> |
-->

| Interface à illustrer | Capture à ajouter |
| --- | --- |
| Accueil, choix du profil et connexion | Écrans d'entrée et formulaire |
| Tableau de bord enseignant et QR dynamique | Séance ouverte et code affiché |
| Tableau de bord étudiant et scanner | Scan et confirmation de présence |
| Historique et liste des présences | Enregistrement et export PDF |

## Architecture technique

```mermaid
flowchart TD
    T["Téléphone enseignant<br/>Flutter — génération QR"]
    E["Téléphone étudiant<br/>Flutter — caméra et GPS"]
    W["Réseau Wi-Fi privé"]
    F["Firebase Emulator Suite<br/>Ordinateur local"]
    A["Authentication — 9099"]
    D["Cloud Firestore — 8080"]
    C["Cloud Functions — 5001"]
    T <--> W
    E <--> W
    W <--> F
    F --> A
    F --> D
    F --> C
    C --> D
    T -. "QR Code affiché et scanné" .-> E
```

| Technologie | Rôle |
| --- | --- |
| Flutter / Dart | Interface mobile, navigation et formulaires |
| Firebase Authentication | Authentification des utilisateurs |
| Cloud Firestore | Profils, cours, groupes, séances et présences |
| Cloud Functions / Node.js | Validation de la présence côté serveur |
| QR Flutter / Mobile Scanner | Génération et lecture des QR Codes |
| Geolocator | Acquisition de la position et de sa précision |
| PDF / Printing | Génération et export des rapports |
| Firebase Emulator Suite | Exécution locale des services Firebase pour la démonstration |

Le réseau Wi-Fi assure la communication avec le backend. Le GPS, indépendamment du Wi-Fi, sert à vérifier la proximité de l'étudiant avec la séance.

### Organisation du code

```text
ump-scanner/
├── lib/
│   ├── main.dart           # Point d'entrée et initialisation
│   ├── auth.dart           # Authentification
│   ├── backend.dart        # Connexion aux services Firebase
│   ├── brand.dart          # Thème graphique
│   ├── interface.dart      # Interfaces et widgets
│   ├── teacher.dart        # Parcours enseignant
│   └── features/           # QR, GPS, présence et PDF
├── assets/images/          # Logo
├── functions/              # Backend et validation serveur
├── integration/            # Tests d'intégration
├── demo/                   # Comptes et services de démonstration
├── test/                   # Tests Flutter
├── firestore.rules         # Règles de sécurité Firestore
├── firebase.json           # Configuration des émulateurs
├── START_WIFI_DEMO.cmd
├── BUILD_WIFI_APK.cmd
└── STOP_WIFI_DEMO.cmd
```

## Installation

### 1. Prérequis

La procédure ci-dessous concerne Windows et deux téléphones Android. Elle est **gratuite** et utilise des comptes fictifs.

- Git : [git-scm.com](https://git-scm.com/)
- Flutter et Dart : [installation Flutter](https://docs.flutter.dev/get-started/install). Environnement de référence testé : Flutter 3.47.7 / Dart 3.13.5 (ou versions compatibles avec `pubspec.yaml`).
- [Android Studio](https://developer.android.com/studio), SDK Android et Platform Tools (SDK 36 utilisé lors de la compilation).
- [Node.js 22](https://nodejs.org/) avec npm.
- Java 21 ou ultérieur pour les émulateurs.
- Deux téléphones Android compatibles (Android 7.0 ou ultérieur selon le build testé), avec caméra et GPS.
- Un réseau local privé et de confiance (Wi-Fi ou partage de connexion personnel).
- Une connexion Internet lors de la première installation des dépendances.

Vérifier l'environnement dans PowerShell :

```powershell
git --version
flutter doctor -v
node -v
npm -v
java -version
```

Installer les composants signalés comme manquants et accepter les licences Android si nécessaire avec `flutter doctor --android-licenses`.

### 2. Récupérer le projet intégré

Ouvrir un terminal dans le dossier de votre choix :

```powershell
git clone -b integration-final https://github.com/khawlaelbohammouchil24-code/ump-scanner.git
cd ump-scanner
```

Si le dépôt est déjà cloné et le dossier de travail est propre :

```powershell
git fetch origin
git switch integration-final
git pull --ff-only origin integration-final
```

La branche `integration-final` regroupe les trois contributions ; la branche `main` conserve la version initiale. Si l'équipe a livré un correctif Android plus récent, récupérer sa version validée avant de compiler.

```powershell
$env:FLUTTER_WINDOWS='false'
flutter pub get
```

### 3. Démarrer le backend Firebase local

1. Connecter l'ordinateur et les deux téléphones au même routeur ou hotspot privé. L'ordinateur peut être connecté en Ethernet au même routeur.
2. Sur Windows, sélectionner le profil réseau **Privé** uniquement sur un réseau de confiance et garder le pare-feu activé.
3. Depuis la racine du projet, exécuter :

```powershell
.\START_WIFI_DEMO.cmd
```

4. Saisir l'adresse IPv4 locale de l'ordinateur proposée par le script.
5. Attendre que le terminal indique que les services sont prêts. Il affiche le mot de passe temporaire des comptes de démonstration.
6. Laisser ce terminal ouvert pendant toute la démonstration.

Si le pare-feu empêche les téléphones de se connecter, autoriser uniquement les ports TCP **9099, 8080 et 5001** sur le profil Privé, en limitant les adresses distantes aux deux téléphones. Suivre les instructions de [WIFI_DEMO.md](WIFI_DEMO.md). Ne pas désactiver le pare-feu ni ouvrir les ports du routeur.

Le mode local utilise le projet fictif `demo-ump`. Il ne nécessite ni compte de facturation, ni déploiement de Cloud Functions, ni configuration de production `google-services.json`. Les émulateurs et le trafic local ne sont pas destinés à un usage en production.

### 4. Compiler l'APK

Dans un **second terminal PowerShell**, toujours à la racine du projet :

```powershell
.\BUILD_WIFI_APK.cmd LAPTOP_IP
```

Remplacer `LAPTOP_IP` par l'adresse IPv4 sélectionnée à l'étape précédente. Le script construit l'APK en mode démonstration avec l'hôte local.

Fichier généré :

```text
build/app/outputs/flutter-apk/app-debug.apk
```

L'APK n'est pas versionné dans Git. Transférer ce même fichier sur les deux téléphones par Quick Share ou USB, puis l'ouvrir pour l'installer. Autoriser temporairement l'installation depuis cette source si Android le demande, puis retirer cette autorisation.

Si l'adresse IP du PC change, reconstruire et réinstaller l'APK. Le câble USB n'est pas nécessaire pendant la démonstration Wi-Fi.

## Démonstration sur deux téléphones

| Téléphone | Type de compte | Identifiant de démonstration |
| --- | --- | --- |
| 1 | Enseignant | `teacher@example.com` |
| 2 | Étudiant | `student@example.com` |

Utiliser le mot de passe temporaire affiché dans le terminal du backend. Les comptes et le cours de démonstration (Développement mobile, groupe G1) sont initialisés localement.

1. **Enseignant :** ouvrir l'application, choisir Enseignant et se connecter.
2. Ouvrir « Générer un QR de présence », sélectionner le cours, définir le rayon et la durée, puis autoriser la localisation précise.
3. Présenter le QR Code dynamique. Il est renouvelé toutes les 15 secondes.
4. **Étudiant :** ouvrir l'application, choisir Étudiant et se connecter.
5. Ouvrir « Scanner un QR de présence », autoriser la caméra et la localisation précise, puis scanner le code.
6. Consulter la confirmation et l'historique de l'étudiant.
7. **Enseignant :** consulter la liste des présences, exporter le PDF, vérifier le rejet d'un scan en double et clôturer la séance.

### Arrêter la démonstration

Déconnecter les comptes. Dans un second terminal :

```powershell
.\STOP_WIFI_DEMO.cmd
```

Supprimer ensuite la règle temporaire du pare-feu si elle a été ajoutée. Les données de démonstration sont temporaires.

### Dépannage

| Problème | Solution |
| --- | --- |
| Connexion au backend impossible | Vérifier que les trois appareils sont sur le même réseau, que le terminal est prêt et que l'APK cible la bonne IPv4. Vérifier les règles du pare-feu. |
| Profil réseau Public | Passer en Privé uniquement pour un réseau personnel de confiance. |
| GPS imprécis | Autoriser la localisation précise, attendre une position correcte ou se rapprocher d'une fenêtre. |
| QR expiré | Scanner le nouveau code après son renouvellement. |
| Wi-Fi isolé | Utiliser un hotspot personnel de confiance permettant la communication entre les appareils. |
| Erreur APK ou démarrage | Vérifier la version intégrée utilisée, les logs Android (`adb logcat`) et recompiler si nécessaire. |

Pour les détails et le mode USB de secours : [WIFI_DEMO.md](WIFI_DEMO.md) et [LOCAL_DEMO.md](LOCAL_DEMO.md). Le mode cloud de production est séparé et n'est pas requis pour la soutenance.

## Tests et validation

Résultats du rapport de tests de l'intégration :

| Vérification | Résultat |
| --- | --- |
| Analyse Flutter | Aucun problème signalé |
| Tests Flutter | 10/10 |
| Tests unitaires backend | 15/15 |
| Tests d'intégration Firestore et règles de sécurité | Réussis |
| Validation QR, GPS simulé, doublons, groupes et clôture | Réussie |
| Génération PDF (0, 1 et 120 enregistrements) | Réussie |
| Compilation et signature de l'APK Android de débogage | Réussies |
| Communication à l'adresse LAN de l'ordinateur | Réussie depuis l'ordinateur |
| Lancement Android | Problème de page blanche corrigé selon l'équipe ; version du correctif à synchroniser si nécessaire |
| Parcours complet sur deux téléphones avec caméra et GPS réels | À documenter par un essai physique complet |

Pour relancer les contrôles :

```powershell
$env:FLUTTER_WINDOWS='false'
flutter pub get
flutter analyze --no-pub
flutter test --no-pub
npm.cmd --prefix functions ci
npm.cmd --prefix functions test
```

Les commandes des tests d'intégration sur les émulateurs sont dans [TEST_REPORT.md](TEST_REPORT.md). Les tests utilisant des coordonnées simulées ne remplacent pas la vérification réelle des capteurs.

## Équipe et contributions

| Membre | Contribution |
| --- | --- |
| Elbohammouchi Khawla | Firebase, authentification, base de données, règles de sécurité, backend et intégration |
| Mohammad Amine Souna | Maquettes, UI/UX, interfaces Flutter, navigation et identité graphique |
| Aya El mir | QR Code, scan, GPS, gestion des présences et export PDF |

**Encadrant :** Pr. Aissa Kerkour El Miad.

| Branche | Contenu |
| --- | --- |
| `main` | Implémentation initiale QR/GPS et présences |
| `firebase-backend` | Services Firebase et validation serveur |
| `frontend-amine` | Frontend original autonome |
| `integration-final` | Application intégrée et démonstration Wi-Fi |

## Documentation complémentaire

- [Guide d'installation et démonstration Wi-Fi](WIFI_DEMO.md)
- [Démonstration locale et secours USB](LOCAL_DEMO.md)
- [Rapport de tests](TEST_REPORT.md)
- [Contributions de l'équipe](TEAM_CONTRIBUTIONS.md)
- [Scénario de soutenance](PRESENTATION_DEMO.md)
- [Configuration Firebase de production (facultative)](FIREBASE_SETUP.md)

---
Projet académique — Université Mohammed Premier.
