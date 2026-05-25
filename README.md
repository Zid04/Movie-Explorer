# 🎬 Movie Explorer

Application Flutter utilisant l'API OMDb pour rechercher des films, afficher leurs détails et gérer une liste de favoris.

---


## Structure du projet

```
lib/
├── main.dart                    # Point d'entrée, Provider, navigation
├── models/
│   ├── movie.dart               # Modèle résultat de recherche
│   └── movie_detail.dart        # Modèle détail d'un film
├── services/
│   └── omdb_service.dart        # Appels HTTP via Dio
    └──   database_service.dart        
├── providers/
│   └── favorites_provider.dart  # Gestion état favoris (Provider)
    └──  catalogue_provider.dart
├── screens/
│   ├── search_screen.dart       # Écran recherche
│   ├── detail_screen.dart       # Écran détail
│   └── favorites_screen.dart    # Écran favoris
    └── catalogue_screen.dart
    └── add_movie_screen.dart
└── widgets/
    ├── movie_tile.dart           # Tuile film réutilisable
    └── movie_poster.dart         # Affichage affiche avec cache
```

---

## Installation

### 1. Clé API OMDb

Créez un compte gratuit sur [https://www.omdbapi.com/apikey.aspx](https://www.omdbapi.com/apikey.aspx) et récupérez votre clé API.

### 2. Fichier `.env`

À la racine du projet, éditez le fichier `.env` :

```
OMDB_API_KEY=votre_cle_api_ici
```

### 3. Installer les dépendances

```bash
flutter pub get
```

### 4. Lancer l'application
-Démarrer un émulateur Android
Depuis Android Studio
Ouvrir Android Studio
Aller dans :
Tools > Device Manager
Cliquer sur :
Create Device
Choisir un appareil virtuel
Télécharger une image Android si nécessaire
Démarrer l’émulateur avec le bouton ▶
-Vérifier les appareils disponibles

Dans le terminal VS Code :

flutter devices

Exemple :

3 connected devices:

Android SDK built for x86
Chrome
Windows
-Lancer l’application
Depuis le terminal VS Code
flutter run

ou :

flutter run -d android

---

## Fonctionnalités

| Fonctionnalité | Points | Implémenté |
|---|---|---|
| Recherche de films 
| Détail d'un film 
| Gestion des favoris 
| Gestion d'état (Provider) 
| États UI (loading/erreur/vide)
| Architecture (service/modèle/UI) 
| Voir un certains nombre de movie dans le catalogue et pouvoir ajouter un film a ce catalogue

-  **Persistance locale** — `shared_preferences` (favoris sauvegardés entre sessions)
-  **Debounce recherche** — Timer Dart natif (500ms)
- **Animations** — `AnimatedSwitcher` sur l'icône favoris, transitions d'écran

---

## Dépendances

```yaml
dio: ^5.4.0                    # Appels HTTP
provider: ^6.1.1               # Gestion d'état
flutter_dotenv: ^5.1.0         # Clé API sécurisée
cached_network_image: ^3.3.1   # Cache des affiches
shared_preferences: ^2.2.2     # Persistance favoris (bonus)
shimmer: ^3.0.0                # Animation de chargement
sqflite: ^2.3.3
path: ^1.9.0
```
#  Prérequis

Avant de lancer le projet, assurez-vous d’avoir installé :

- Flutter
- Android Studio
- Android SDK
- VS Code avec les extensions Flutter et Dart
- Un émulateur Android ou Google Chrome

Vérifiez l’installation avec :

```bash
flutter doctor

---

# 👨‍💻 Auteur

Développé par **Veronique Zida Fanta Owona **

- GitHub : https://github.com/zid04

Projet réalisé avec Flutter dans le cadre d’un projet de développement mobile.