# Application de gestion des Rollers à Assistance Électrique

Cette application a plusieurs objectifs : l'obtention des données des rollers (vitesse, batterie, kilomètres parcourus), la planification d'un trajet et l'enseignement de la pratique des rollers aux débutants qui souhaiteraient essayer.

---

## Langages, librairies et frameworks utilisés

Pour ce projet, nous avons choisi d'utiliser Dart/Flutter, qui nous a semblé le langage et framework le plus rapide à prendre en main pour réaliser une application mobile multiplateforme.

### Flutter & Dart

| Élément | Rôle |
|---|---|
| `Flutter` | Framework UI multiplateforme |
| `Dart` | Langage de programmation |
| `Material 3` | Système de design (thème clair/sombre) |
| `IndexedStack` | Navigation entre pages sans rechargement |
| `ValueNotifier` / `ValueListenableBuilder` | Réactivité de l'interface aux données BLE |

### Librairies Flutter

| Librairie | Rôle |
|---|---|
| `flutter_blue_plus` | Scan, connexion et communication BLE avec l'ESP32 |
| `permission_handler` | Gestion des permissions Bluetooth et localisation (Android/iOS) |
| `geolocator` | Récupération de la position GPS de l'utilisateur |
| `http` | Appels à l'API Google Maps Directions |
| `flutter_staggered_grid_view` | Grille masonry sur la page Dashboard |
| `integration_test` | Tests d'intégration bout-en-bout |

### Librairies Arduino (ESP32)

Pour connecter le microcontrôleur des rollers (ESP32), le téléphone et la bague de contrôle en Bluetooth Low Energy, nous avons utilisé les librairies BLE suivantes :

| Librairie | Rôle |
|---|---|
| `BLEDevice` | Initialisation du stack BLE sur l'ESP32 |
| `BLEServer` | Mode serveur GATT (exposé à l'application Flutter) |
| `BLEUtils` | Utilitaires BLE |
| `BLE2902` | Descripteur CCCD pour activer les notifications |

### UUIDs BLE (service Nordic UART)

| Caractéristique | UUID | Propriété |
|---|---|---|
| Service | `6E400001-B5A3-F393-E0A9-E50E24DCCA9E` | — |
| RX (téléphone → ESP32) | `6E400002-B5A3-F393-E0A9-E50E24DCCA9E` | WRITE |
| TX (ESP32 → téléphone) | `6E400003-B5A3-F393-E0A9-E50E24DCCA9E` | NOTIFY |

---

## Architecture du projet

```
/
├── .gitlab-ci.yml
├── app/
│   ├── lib/
│   │   ├── main.dart                        # Point d'entrée, navigation principale
│   │   ├── config/
│   │   │   ├── api_config.dart              # Clé Google Maps (via --dart-define)
│   │   │   └── app_background.dart          # Fond dégradé et widget AppGradientBackground
│   │   ├── pages/
│   │   │   ├── stat.dart                    # Dashboard (vitesse, batterie)
│   │   │   ├── trajet.dart                  # Planification d'itinéraire
│   │   │   ├── entretien.dart               # État détaillé des rollers
│   │   │   ├── tutoriels.dart               # Apprentissage par niveaux
│   │   │   ├── sav.dart                     # Support & Contact
│   │   │   └── bluetooth_scan.dart          # Scan et connexion BLE
│   │   └── services/
│   │       └── battery_service.dart         # Singleton ValueNotifier partagé
│   ├── test/
│   │   ├── unit/
│   │   │   ├── battery_service_test.dart
│   │   │   ├── signal_strength_test.dart
│   │   │   └── trajet_logic_test.dart
│   │   ├── widget/
│   │   │   ├── main_navigation_test.dart
│   │   │   └── sav_bluetooth_test.dart
│   │   └── integration/
│   │       └── app_integration_test.dart
│   └── pubspec.yaml
└── ArduinoBluetooth/
    ├── ESP32BluetoothApp/
    │   └── ESP32BluetoothApp.ino            # Sketch serveur BLE (UART)
    ├── ESP32BluetoothApp_test/
    │   └── ESP32BluetoothApp_test.ino       # Tests unitaires AUnit
    ├── ESP32BluetoothRemote/
    │   └── ESP32BluetoothRemote.ino         # Sketch client BLE (bague de contrôle)
    └── ESP32BluetoothRemote_test/
        └── ESP32BluetoothRemote_test.ino    # Tests unitaires AUnit
```

---

## Configuration de la clé Google Maps

La clé Google Maps n'est pas stockée en dur dans le code. Elle doit être fournie au lancement via `--dart-define`.

Exemple de lancement :

```bash
flutter run --dart-define=GOOGLE_MAPS_API_KEY=votre_cle_google_maps
```

Exemple de build APK :

```bash
flutter build apk --dart-define=GOOGLE_MAPS_API_KEY=votre_cle_google_maps
```

> **Note :** Si la clé est absente, la page Trajet affiche un message d'erreur explicite et n'effectue aucune requête réseau.

---

## Les différentes pages de l'application

### Dashboard (`stat.dart`)

Page principale de l'application. Elle affiche en temps réel :

- Une **jauge de vitesse** semi-circulaire (vitesse actuelle, moyenne et maximale en km/h), rendue via un `CustomPainter` avec un dégradé vert → jaune → rouge.
- La **distance parcourue** en kilomètres lors de la session.
- L'**état des batteries** gauche et droite avec des barres de progression. Quand l'ESP32 n'est pas encore connecté, des valeurs simulées sont affichées avec un message d'avertissement.

L'AppBar indique en permanence le statut de connexion BLE ("Connecté" en vert / "Déconnecté" en rouge) via un `ValueListenableBuilder` abonné au `BatteryService`.

### Trajet (`trajet.dart`)

Permet de planifier un trajet en tenant compte de l'énergie restante :

- L'**origine** est préremplie automatiquement avec la position GPS de l'utilisateur (via `geolocator`) au chargement de la page. L'utilisateur peut également la saisir manuellement.
- La **destination** est saisie librement.
- L'application appelle l'**API Google Maps Directions** en mode piéton (`mode=walking`) avec un timeout de 10 secondes.
- En cas de succès, elle affiche la **distance**, la **durée estimée**, la **consommation batterie estimée** (1 % par km), la **batterie restante** après le trajet pour chaque roller, et une **carte statique** du trajet.
- Les codes d'erreur de l'API (`REQUEST_DENIED`, `ZERO_RESULTS`, `OVER_QUERY_LIMIT`, `INVALID_REQUEST`) donnent lieu à des messages explicites en français.

### Entretien (`entretien.dart`)

Page de suivi détaillé de l'état des rollers :

- **Batteries** : niveau gauche/droite (en %), nombre de cycles de charge sur le total maximal (47/300), et un indicateur d'état de santé général.
- **Distance parcourue** : distance totale et usure moyenne en pourcentage, avec un code couleur vert/orange selon le seuil de 70 %.
- **État des roues** : 4 roues (AV Gauche, AV Droite, AR Gauche, AR Droite) avec leur pourcentage d'usure individuel et une usure moyenne calculée automatiquement.
- **Conseils d'entretien** : liste de 4 conseils cochables (nettoyage, charge à 80 %, vérification mensuelle, rotation des roues), avec barrage visuel des items cochés.

### Apprentissage (`tutoriels.dart`)

Page d'apprentissage structurée en trois niveaux (Débutant, Intermédiaire, Avancé) :

- Un **sélecteur de niveau** permet de basculer entre les parcours. La progression affiche le nombre de leçons complétées sur le total du niveau.
- Chaque leçon est un **accordéon dépliable** contenant les étapes numérotées et un espace vidéo de démonstration (placeholder).
- **Niveau Débutant** (4 leçons) : porter les rollers, position de base, premiers déplacements, freinage en T.
- **Niveau Intermédiaire** (3 leçons) : virage en carving, freinage avancé, gestion de l'assistance.
- **Niveau Avancé** (3 leçons) : technique en groupe, optimisation de la batterie, conduite tout-terrain.
- Une section **Consignes de sécurité** (équipement, vérifications avant départ, conditions météo, code de la route) et des **astuces pro** sont affichées en permanence.

### Connexion Bluetooth (`bluetooth_scan.dart`)

Page de gestion de la connexion BLE, accessible via l'icône Bluetooth de l'AppBar :

- **Scan** : démarre un scan BLE de 10 secondes en mode `lowLatency` après vérification des permissions (`bluetoothScan`, `bluetoothConnect`, `locationWhenInUse`) et de l'état de l'adaptateur.
- **Filtre** : champ de recherche permettant de filtrer les appareils détectés par nom. Les résultats sont triés par force de signal décroissante (meilleur signal en premier).
- **Force du signal** : chaque appareil affiché dans la liste indique son RSSI en dBm avec une barre de progression et un label qualitatif (Excellent / Bon / Acceptable / Faible / Très faible).
- **Connexion** : un tap sur "Connecter" établit la connexion GATT et lit automatiquement le **service Batterie BLE standard** (UUID `0x180F`, caractéristique `0x2A19`) pour récupérer le niveau.
- **BatteryService** : après connexion réussie, le niveau et le nom de l'appareil sont publiés dans le singleton `BatteryService` qui notifie en temps réel toutes les pages abonnées.
- **Déconnexion** : un bouton dédié permet de se déconnecter proprement et efface les données du `BatteryService`.

### SAV (`sav.dart`)

Page de support et contact :

- Coordonnées de l'équipe Théière 418 (email, téléphone, horaires).
- Bouton "Contacter le support".
- Section FAQ avec 3 problèmes fréquents : problème de connexion, batterie qui se décharge vite, données non synchronisées.

---

## Firmware ESP32

### `ESP32BluetoothApp.ino` — Serveur BLE

Ce sketch transforme l'ESP32 des rollers en serveur GATT BLE utilisant le protocole Nordic UART Service. Il expose deux caractéristiques :

- **RX** (`WRITE`) : reçoit des commandes depuis l'application Flutter et les affiche sur le port série.
- **TX** (`NOTIFY`) : envoie des données vers l'application. Les messages saisis dans le moniteur série sont transmis via notification BLE.

La machine d'états de la `loop()` gère la reconnexion automatique : dès qu'un client se déconnecte, l'advertising reprend après 500 ms.

### `ESP32BluetoothRemote.ino` — Client BLE (bague de contrôle)

Ce sketch se connecte en tant que client BLE à une bague de contrôle HID (profil `0x1812`, caractéristique `0x2A4D`) et pilote les moteurs des rollers via PWM :

- **Bouton Haut** (`pData[3] == 32`) : accélère de 25/255 par appui.
- **Bouton Bas** (`pData[3] == 200`) : décélère de 25/255 par appui.
- **Bouton Centre** (`pData[1] == 44` et `pData[3] == 244`) : frein d'urgence, remet la vitesse à 0.

Un debounce de 250 ms est appliqué pour éviter les actions multiples. La vitesse est toujours clampée entre 0 et 255 par `updateMotors()`. En cas de perte de connexion BLE, la sécurité de la `loop()` remet la vitesse à 0.

> ⚠️ **Bug connu :** la ligne 113 contient `pdateMotors()` au lieu de `updateMotors()`, ce qui empêche la compilation de la branche de sécurité. Ce bug est documenté et tracé par le test `bug_pdateMotors_faute_frappe_doit_etre_corrigee`.

---

## Tests et déploiement

### Prérequis

Vérifier que les dépendances de test sont présentes dans `app/pubspec.yaml` :

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  integration_test:
    sdk: flutter
```

Pour les tests Arduino, installer la bibliothèque **AUnit** via Arduino IDE :
`Sketch → Include Library → Manage Libraries → rechercher "AUnit"`.

### Lancer les tests Flutter

```bash
# Depuis le dossier app/

# Tests unitaires uniquement
flutter test test/unit/

# Tests widget uniquement
flutter test test/widget/

# Tous les tests unitaires et widget
flutter test

# Tests d'intégration (appareil physique ou émulateur requis)
flutter test test/integration/app_integration_test.dart

# Rapport de couverture
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

### Lancer les tests Arduino (framework AUnit)

1. Ouvrir `ESP32BluetoothApp_test/ESP32BluetoothApp_test.ino` ou `ESP32BluetoothRemote_test/ESP32BluetoothRemote_test.ino` dans Arduino IDE.
2. Sélectionner la carte **ESP32 Dev Module**.
3. Compiler et uploader sur l'ESP32.
4. Ouvrir le Moniteur Série à **115200 baud** — les résultats s'affichent automatiquement :

```
TestRunner started on 18 test(s).
Test notify_bouton_haut_accelere passed.
Test notify_bouton_bas_ralentit passed.
...
TestRunner summary: 18 passed, 0 failed, out of 18 test(s).
```

---

### Tests unitaires et tests d'intégration

Avant chaque test, l'application est ouverte au préalable.

#### Tests de navigation

**Page Dashboard :**

1. Passage de la page `Dashboard` à la page `Trajet` grâce au bouton en bas de la page.
2. Passage de la page `Dashboard` à la page `Entretien` grâce au bouton en bas de la page.
3. Passage de la page `Dashboard` à la page `Apprentissage` grâce au bouton en bas de la page.
4. Passage de la page `Dashboard` à la page `SAV` grâce au bouton en haut de la page.
5. Passage de la page `Dashboard` à la page `Bluetooth` grâce au bouton en haut de la page.

**Page Trajet :**

1. Passage de la page `Trajet` à la page `Dashboard` grâce au bouton en bas de la page.
2. Passage de la page `Trajet` à la page `Entretien` grâce au bouton en bas de la page.
3. Passage de la page `Trajet` à la page `Apprentissage` grâce au bouton en bas de la page.
4. Passage de la page `Trajet` à la page `SAV` grâce au bouton en haut de la page.
5. Passage de la page `Trajet` à la page `Bluetooth` grâce au bouton en haut de la page.

**Page Entretien :**

1. Passage de la page `Entretien` à la page `Trajet` grâce au bouton en bas de la page.
2. Passage de la page `Entretien` à la page `Dashboard` grâce au bouton en bas de la page.
3. Passage de la page `Entretien` à la page `Apprentissage` grâce au bouton en bas de la page.
4. Passage de la page `Entretien` à la page `SAV` grâce au bouton en haut de la page.
5. Passage de la page `Entretien` à la page `Bluetooth` grâce au bouton en haut de la page.

**Page Apprentissage :**

1. Passage de la page `Apprentissage` à la page `Trajet` grâce au bouton en bas de la page.
2. Passage de la page `Apprentissage` à la page `Entretien` grâce au bouton en bas de la page.
3. Passage de la page `Apprentissage` à la page `Dashboard` grâce au bouton en bas de la page.
4. Passage de la page `Apprentissage` à la page `SAV` grâce au bouton en haut de la page.
5. Passage de la page `Apprentissage` à la page `Bluetooth` grâce au bouton en haut de la page.

**Page SAV :**

1. Vérification de l'affichage de l'email, du téléphone et des horaires de l'équipe Théière 418.
2. Vérification de l'affichage des 3 items de la FAQ (Problème de connexion, Batterie qui se décharge vite, Données non synchronisées).
3. Retour vers la page précédente via le bouton en haut à gauche.

**Page Bluetooth :**

1. Vérification que "Aucun appareil connecté" est affiché avant tout scan.
2. Démarrage du scan : le bouton passe à l'état désactivé avec le label "Scan en cours...".
3. Saisie d'un texte dans le champ de filtre → l'icône de nettoyage (croix) apparaît.
4. Effacement du filtre via le bouton croix → le champ se vide.
5. Vérification que le bouton "Déconnecter" s'affiche après une connexion réussie.

#### Tests d'intégration (`app_integration_test.dart`)

Les tests d'intégration valident des scénarios complets de bout en bout sur l'application entière. Ils nécessitent un appareil physique, un émulateur Android ou le driver Linux desktop.

**Navigation complète :**

1. Depuis la `StatPage`, navigation vers `Trajet` via la barre du bas → vérification que la page Trajet est affichée.
2. Navigation vers `Entretien` puis retour sur `Dashboard` → vérification que l'`IndexedStack` affiche la bonne page à chaque étape.
3. Tap sur l'icône `support_agent` dans l'AppBar → vérification que la `SavPage` s'ouvre en route poussée (présence du bouton retour).
4. Retour depuis la `SavPage` → vérification que la page précédente est restaurée.

**Flux BLE vers Dashboard :**

1. Simulation d'une connexion BLE via `BatteryService.instance.setBattery(percent: 72, name: 'Roller G')` → l'AppBar affiche "Connecté" en vert et le nom de l'appareil apparaît sur la `StatPage`.
2. Le texte "Valeurs simulées en attente de connexion BLE" disparaît après la connexion.
3. Appel à `BatteryService.instance.clear()` → l'AppBar repasse à "Déconnecté" en rouge et le texte "Valeurs simulées" réapparaît.

**Validation UI de la TrajetPage :**

1. Soumission du formulaire avec les champs origine et destination vides → le message `'Veuillez remplir les deux champs'` s'affiche.

#### Tests de récupération de données

**BatteryService :**

1. Appel à `setBattery(percent: 75, name: 'Roller G')` → `level.value` vaut 75 et `deviceName.value` vaut `'Roller G'`.
2. Appel à `setBattery(percent: null)` → `level.value` est null.
3. Appel à `clear()` après une connexion → `level.value` et `deviceName.value` repassent à null.
4. Vérification que les `ValueNotifier` notifient leurs listeners après chaque appel à `setBattery()` et `clear()`.

**Calcul de consommation batterie (TrajetPage) :**

1. Une distance de 5 km produit une consommation estimée de 5 %.
2. Une consommation dépassant le niveau actuel de la batterie est clampée à 0 % (pas de valeur négative).
3. Les champs vides à la soumission du formulaire produisent le message `'Veuillez remplir les deux champs'`.
4. L'absence de clé API produit le message d'erreur correspondant sans lancer de requête HTTP.

**Force du signal BLE (`_getSignalStrength`) :**

1. Un RSSI de -49 dBm retourne le label `'Excellent'` et une valeur de `1.0`.
2. Un RSSI de -70 dBm retourne le label `'Bon'`.
3. Un RSSI de -101 dBm retourne le label `'Très faible'` et la couleur rouge.
4. La valeur retournée est toujours dans l'intervalle `[0.0, 1.0]` pour tout RSSI.

**Firmware ESP32 (AUnit) :**

1. `updateMotors()` avec `currentSpeed = 300` → valeur clampée à 255 sur le pin PWM.
2. `updateMotors()` avec `currentSpeed = -10` → valeur clampée à 0.
3. Réception du paquet `{0, 0, 0, 32}` → `currentSpeed` augmente de `speedStep` (25).
4. Réception du paquet `{0, 0, 0, 200}` → `currentSpeed` diminue de `speedStep`.
5. Réception du paquet `{0, 44, 0, 244}` → `currentSpeed` passe à 0 (freinage d'urgence).
6. Paquet de longueur < 4 octets → ignoré sans modifier `currentSpeed`.
7. Deux pressions rapides (< 250 ms) → la deuxième est ignorée par le debounce.
8. Perte de connexion BLE avec `currentSpeed > 0` → la sécurité de la `loop()` remet la vitesse à 0.

#### Récapitulatif des cas de test

| Catégorie | Fichier | Cas |
|---|---|---|
| Unitaire Flutter | `battery_service_test.dart` | 9 |
| Unitaire Flutter | `signal_strength_test.dart` | 13 |
| Unitaire Flutter | `trajet_logic_test.dart` | 14 |
| Widget Flutter | `main_navigation_test.dart` | 10 |
| Widget Flutter | `sav_bluetooth_test.dart` | 11 |
| Intégration Flutter | `app_integration_test.dart` | 6 |
| Unitaire Arduino | `ESP32BluetoothApp_test.ino` | 11 |
| Unitaire Arduino | `ESP32BluetoothRemote_test.ino` | 18 |
| **Total** | | **92 cas** |

---

### Pipeline CI/CD

Nous avons choisi de créer un APK pour déployer notre application.

La pipeline CI/CD GitLab est déclenchée automatiquement à chaque push sur le dépôt. Elle comprend quatre stages :

**Stage `check` :**
- `static_analysis` : exécute `flutter analyze` pour vérifier la qualité statique du code et détecter toute erreur ou avertissement.

**Stage `test` :**
- `unit_tests` : exécute `flutter test test/unit/` avec génération d'un rapport de couverture de code au format Cobertura, visible directement dans l'interface GitLab sur chaque merge request.
- `widget_tests` : exécute `flutter test test/widget/` via un display virtuel (`Xvfb`). Ce job est en `allow_failure: true` car il dépend de la disponibilité du display sur le runner.

**Stage `integration` :**
- `integration_tests` : exécute `flutter test test/integration/app_integration_test.dart` avec le driver Linux desktop (`-d linux`). Se déclenche uniquement si `unit_tests` et `widget_tests` sont terminés. Les artefacts sont conservés 3 jours, même en cas d'échec (`when: always`). Ce job est en `allow_failure: true` car il nécessite un environnement de rendu graphique sur le runner.

**Stage `build` :**
- `build_android` : compile l'application et génère un APK dans le dossier `APK/`. Ne se déclenche que si `unit_tests` et `integration_tests` passent. L'APK est conservé comme artefact pendant 1 semaine.

La clé Google Maps est injectée via une variable secrète GitLab (`GOOGLE_MAPS_API_KEY`). Pour la configurer : **Settings → CI/CD → Variables**, cocher *Masked*.

```yaml
# Extrait de .gitlab-ci.yml
stages:
  - check
  - test
  - integration
  - build

unit_tests:
  stage: test
  script:
    - flutter test test/unit/ --reporter=expanded --coverage

integration_tests:
  stage: integration
  script:
    - flutter test test/integration/app_integration_test.dart
      --reporter=expanded
      -d linux
  allow_failure: true
  needs:
    - unit_tests
    - widget_tests

build_android:
  stage: build
  script:
    - flutter build apk --dart-define=GOOGLE_MAPS_API_KEY=$GOOGLE_MAPS_API_KEY
  needs:
    - unit_tests
    - integration_tests
```
