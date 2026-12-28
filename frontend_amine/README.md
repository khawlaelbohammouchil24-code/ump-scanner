# UMP Scanner — interface autonome

Mohammad Amine a conçu et développé cette interface Flutter. Khawla la publie en son nom avec son autorisation.

## Lancer la maquette

Utilisez Flutter avec Dart >= 3.14.2 et < 4.0.0. Vérifiez la version avec `flutter --version`. Depuis la racine du dépôt, avec Chrome installé et la cible web activée, lancez les commandes suivantes.

```sh
cd frontend_amine
flutter pub get
flutter run -d chrome
```

Dans ce même dossier, utilisez `flutter analyze` et `flutter test`. Le test couvre la validation du formulaire étudiant et la modification du profil.

## Parcours disponibles

- Accueil illustré, choix Étudiant ou Enseignant et connexion avec validation locale. Pour explorer, utilisez une adresse fictive et un mot de passe de test.
- Tableau de bord étudiant, statistiques de présence et écran de scan.
- Tableau de bord enseignant, réglage du rayon et de la durée de validité, aperçu du QR, historique et action d’export PDF.
- Menu latéral, navigation inférieure, profil modifiable, paramètres et déconnexion.

## Ressources et limites

Le fichier `lib/main.dart` contient les écrans et le dessin du campus. Le logo se trouve dans `assets/images/ump_logo.png`. Le thème demande Roboto sans fichier de police personnalisé. Flutter fournit les icônes Material. Le projet utilise `material_ui` et les outils de développement `flutter_test` et `flutter_lints`. La dépendance inutilisée `cupertino_icons` a été retirée.

Les données sont locales et les changements de profil ne sont pas persistants. Les icônes de QR et de scan illustrent le parcours. Cette maquette ne se connecte pas à Firebase, à la caméra ni au GPS. Elle ne valide aucune présence réelle et ne produit pas de PDF. Aucun identifiant de production n’est nécessaire.
