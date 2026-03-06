# Application de gestion des Rollers à Assistance Électrique

Cette application à plusieurs objectifs qui sont l'optention des données du rollers (vitesse, batterie, kilomètres parcourus), la planification d'un trajet et enseigner les rollers aux débutants qui souhaiteraient essayer.

## Langages, librairies et frameworks utilisés

Pour ce projet, nous avons choisi d'utiliser le dart/Flutter qui nous a semblé comme langages de programmation le plus facile et rapide à prendre en main pour réaliser une application.

Nous avons aussi eu besoin de connecter le microcontroleur de nos rollers (une ESP32), notre téléphone et une bague de contrôle de l'assistance en Bluetooth à l'application, nous avons donc utilisé les libraires BLE suivantes :
- Device
- Server
- Utils
- 2902

### Configuration de la clé Google Maps

La clé Google Maps n'est plus stockée en dur dans le code. Elle doit être fournie au lancement via `--dart-define`.

Exemple de lancement:

```bash
flutter run --dart-define=GOOGLE_MAPS_API_KEY=votre_cle_google_maps
```

Exemple de build APK:

```bash
flutter build apk --dart-define=GOOGLE_MAPS_API_KEY=votre_cle_google_maps
```

## Les différentes pages de l'application

### Dashboard

La page Dashboard est la page principale de l'application, elle résume la vitesse des rollers (maximum, actuelle approximé et la vitesse moyenne).

Elle indique aussi si les rollers sont connectés ou non, la distance et l'énergie restante dans les rollers.

### Trajet

La page trajet permet de planifier ses trajets par rapport à l'énergie restante dans les rollers.

L'application va ainsi proposer un chemin avec aucun ou plusieurs trajets pour recharger les patins.

À noter que l'utilisateur peut tout de même utiliser les rollers sans batterie, mais il faudra fournir plus d'effort.

### Entretien

La page entretien est une copie de la page dashboard mais avec beaucoup plus de détails et d'informations sur les patins.

On peut y retrouver les niveaux de batteries de chaque roller et leur état de santé. Nous avons aussi la distance totale parcouru et l'usure moyenne (approximative) qui est affichés.

L'état des roues est aussi indiqué et il est calculé approximativement en fonction de la distance totale parcouru par les rollers.

En bonus, nous avons ajouté une partie "Conseils d'entretien" pour aider l'utilisateur à conserver ses patins dans le meilleur état possible.

### Apprentissage

La page d'apprentissage permet à l'utilisateur d'apprendre à utiliser les rollers à assistance électrique. Les tutoriels sur celle-ci peuvent convenir à n'importe quel type d'utilisateur (débutant ou avancé).

Les leçons sont accompagnés de vidéos de démonstration pour aider au mieux les utilisateurs.

De plus, nous avons ajouté des consignes de sécurité et des astuces pour être en tout sécurité.

### Connexion Bluetooth

La page de connexion Bluetooth permet de connecter son appareil aux rollers afin de récupérer les données de ceux-ci.

La récupération des données est essentielles afin d'entretenir correctement ses patins et de planifier au mieux ces trajets.

### SAV

La page SAV permet de contacter l'équipe en cas de problème avec les rollers, on y retrouve l'adresse mail, le numéro de téléphone et les horaires d'appels.

On retrouve aussi une FAQ pour des problèmes fréquents.

## Test et déploiement de l'application

### Tests unitaires et tests d'intégrations

Avant chaque test, l'application est ouverte au préalable.

#### Tests de navigation

Page Dashboard :

1. Passage de la page 'Dashboard' à la page 'Trajet' grâce au bouton en bas de la page
2. Passage de la page 'Dashboard' à la page 'Entretien' grâce au bouton en bas de la page
3. Passage de la page 'Dashboard' à la page 'Apprentissage' grâce au bouton en bas de la page
4. Passage de la page 'Dashboard' à la page 'SAV' grâce au bouton en haut de la page
5. Passage de la page 'Dashboard' à la page 'BlueTooth' grâce au bouton en haut de la page

Page Trajet :

1. Passage de la page 'Trajet' à la page 'Dashboard' grâce au bouton en bas de la page
2. Passage de la page 'Trajet' à la page 'Entretien' grâce au bouton en bas de la page
3. Passage de la page 'Trajet' à la page 'Apprentissage' grâce au bouton en bas de la page
4. Passage de la page 'Trajet' à la page 'SAV' grâce au bouton en haut de la page
5. Passage de la page 'Trajet' à la page 'BlueTooth' grâce au bouton en haut de la page

Page Entretien :

1. Passage de la page 'Entretien' à la page 'Trajet' grâce au bouton en bas de la page
2. Passage de la page 'Entretien' à la page 'Dashboard' grâce au bouton en bas de la page
3. Passage de la page 'Entretien' à la page 'Apprentissage' grâce au bouton en bas de la page
4. Passage de la page 'Entretien' à la page 'SAV' grâce au bouton en haut de la page
5. Passage de la page 'Entretien' à la page 'BlueTooth' grâce au bouton en haut de la page

Page Apprentissage :

1. Passage de la page 'Apprentissage' à la page 'Trajet' grâce au bouton en bas de la page
2. Passage de la page 'Apprentissage' à la page 'Entretien' grâce au bouton en bas de la page
3. Passage de la page 'Apprentissage' à la page 'Dashboard' grâce au bouton en bas de la page
4. Passage de la page 'Apprentissage' à la page 'SAV' grâce au bouton en haut de la page
5. Passage de la page 'Apprentissage' à la page 'BlueTooth' grâce au bouton en haut de la page

Page SAV :


Page BlueTooth :




#### Tests de récupération de données



####

### Pipeline CI/CD

Nous avons choisi de créer un APK pour déployer notre application.

Cependant, il fallait rendre la création de l'APK automatique à chaque nouvelle version de l'app, donc nous avons fait une pipeline CI/CD.
Elle possède un job deploy qui crée l'apk dans un dossier apk et un autre job qui analyse le code après chaque push pour vérifier si il y a une erreur.