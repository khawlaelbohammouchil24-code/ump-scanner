# ump-scanner
Application mobile de gestion des présences par QR Code et géolocalisation, développée avec Flutter et Firebase.
# UMP SCANNER

### Présence par QR Code et géolocalisation

Projet universitaire de développement mobile réalisé dans le cadre de la formation Informatique Appliquée à l'Université Mohammed Premier.

## Description du projet

UMP SCANNER est une application mobile visant à digitaliser et à simplifier la gestion des présences des étudiants grâce à l'utilisation de QR Codes temporaires et à la vérification de la géolocalisation.

## Fonctionnalités prévues

### Espace étudiant

- Authentification
- Scan du QR Code de présence
- Vérification de la géolocalisation
- Confirmation de présence
- Consultation de l'historique des présences

### Espace enseignant

- Authentification
- Gestion des séances
- Génération de QR Codes temporaires
- Consultation des présences
- Exportation des listes au format PDF

## Technologies envisagées

- Flutter & Dart
- Firebase Authentication
- Cloud Firestore
- Mobile Scanner
- QR Flutter
- Geolocator
- Provider
- Go Router
- PDF & Printing
- Git & GitHub

## Architecture

- Presentation Layer
- Domain Layer
- Data Layer

## Équipe de développement

| Membre | Responsabilités |
|---|---|
| Elbohammouchi Khawla | Coordination, Firebase, authentification, base de données et intégration |
| Mohammad Amine Souna | Espace enseignant, gestion des séances et génération des QR Codes |
| Aya El mir | Espace étudiant, scan des QR Codes et géolocalisation |

## Encadrement

**Encadrant :** Pr. Aissa Kerkour El Miad

**Université :** Université Mohammed Premier

**Module :** Développement Mobile

**Année universitaire :** 2026-2027

## État du projet

En phase de conception et de validation.

Le développement débutera après validation de la proposition et des choix techniques par l'encadrant.

## 📄 Project Documentation

[View the Cahier des Charges](docs/CAHIER%20DES%20CHARGES.pdf)

## Integration Firebase · firebase-backend

The design-stage status above describes the original proposal. This branch connects the screens to Firebase. Start with [Firebase setup and demo](FIREBASE_SETUP.md), then see [backend explanation and schema](BACKEND_EXPLANATION.md) and [integration report](PULL_REQUEST.md). Deployment and physical-device checks remain necessary.

### Rehearse without billing

See [Local demo](LOCAL_DEMO.md) for the Windows launcher, disposable teacher and student profiles and an automated server check. The emulator mode requires an explicit UMP_DEMO flag. Ordinary builds continue to use your Firebase configuration.
