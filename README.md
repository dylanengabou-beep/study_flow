# StudyFlow

Application Flutter de gestion des cours et des devoirs pour les étudiants.
Elle permet de noter ses cours, de planifier ses devoirs et de suivre sa progression, sans connexion Internet.

Projet final du cours **Développement d'applications**, 2e année, Techniques des systèmes informatiques, Collège Boréal.

- **Auteur :** Dylane Ngabou
- **Professeur :** Youness Boukouchi
- **Prototype :** réalisé avec Figma (atelier 3)

## Aperçu

| Accueil | Mes devoirs | Agenda | Profil |
|:---:|:---:|:---:|:---:|
| ![Accueil](docs/captures/01-accueil.png) | ![Mes devoirs](docs/captures/02-devoirs.png) | ![Agenda](docs/captures/08-agenda.png) | ![Profil](docs/captures/09-profil.png) |

| Détail d'un devoir | Formulaire devoir | Mes cours | Détail d'un cours |
|:---:|:---:|:---:|:---:|
| ![Détail d'un devoir](docs/captures/04-detail-devoir.png) | ![Formulaire devoir](docs/captures/03-formulaire-devoir.png) | ![Mes cours](docs/captures/05-mes-cours.png) | ![Détail d'un cours](docs/captures/07-detail-cours.png) |

| Recherche | Notifications | Formulaire cours | Paramètres |
|:---:|:---:|:---:|:---:|
| ![Recherche](docs/captures/11-recherche.png) | ![Notifications](docs/captures/12-notifications.png) | ![Formulaire cours](docs/captures/06-formulaire-cours.png) | ![Paramètres](docs/captures/10-parametres.png) |

## Fonctionnalités

**Devoirs**
- Ajouter, modifier et supprimer un devoir (avec confirmation avant la suppression)
- Choisir le cours, la date, l'heure, la priorité (basse, moyenne, haute) et une description
- Marquer un devoir comme terminé
- Filtrer la liste : tous, à venir, en retard, terminés
- Voir le temps restant avant l'échéance

**Cours**
- Ajouter, modifier et supprimer un cours (code, nom, professeur, couleur)
- Voir la progression et les devoirs de chaque cours
- Supprimer un cours supprime aussi ses devoirs

**Recherche et notifications**
- Chercher dans les devoirs et les cours ; les résultats changent à chaque lettre tapée
- Filtrer les résultats : tout, devoirs ou cours
- Voir les devoirs en retard et ceux à remettre dans les 48 prochaines heures
- Badge rouge sur la cloche de l'Accueil avec le nombre d'alertes

**Suivi et préférences**
- Progression globale et statistiques sur l'Accueil
- Agenda par semaine avec les échéances de chaque jour
- Profil modifiable et option de rappel activée par défaut ou non
- Réinitialisation des données

## Les 12 interfaces

| Interface | Fichier dans `lib/screens/` |
|---|---|
| Accueil | `accueil_screen.dart` |
| Mes devoirs | `devoirs_screen.dart` |
| Nouveau / Modifier un devoir | `formulaire_devoir_screen.dart` |
| Détail d'un devoir | `detail_devoir_screen.dart` |
| Mes cours | `mes_cours_screen.dart` |
| Nouveau / Modifier un cours | `formulaire_cours_screen.dart` |
| Détail d'un cours | `detail_cours_screen.dart` |
| Agenda | `agenda_screen.dart` |
| Profil | `profil_screen.dart` |
| Paramètres | `parametres_screen.dart` |
| Recherche | `recherche_screen.dart` |
| Notifications | `notifications_screen.dart` |

`main_screen.dart` contient la barre de navigation qui relie les quatre onglets.

## Technologies

| Outil | Rôle |
|---|---|
| Flutter 3.47 / Dart 3.13 | Développement de l'application |
| `hive_ce`, `hive_ce_flutter` | Base de données locale |
| `intl`, `flutter_localizations` | Dates et interface en français |
| Git et GitHub | Gestion des versions |

## Architecture

```text
lib/
├── main.dart      Démarrage : ouverture de la base de données, langue, thème
├── models/        Cours et Devoir (conversion vers et depuis la base)
├── services/      DatabaseService (cours, devoirs) et ParametresService (préférences)
├── screens/       Les écrans de l'application
├── widgets/       Composants réutilisables (cartes, avatar, filtres, barre de navigation)
└── utils/         Couleurs, thème et formatage des dates
```

Les écrans n'accèdent jamais directement à Hive : ils passent par les services.
Quand une donnée change, les écrans concernés se mettent à jour automatiquement grâce à `ListenableBuilder`.

### Données enregistrées

| Boîte Hive | Contenu |
|---|---|
| `cours` | code, nom, professeur, couleur |
| `devoirs` | titre, cours lié, échéance, priorité, description, rappel, état |
| `parametres` | nom, programme, rappel par défaut |

Trois cours et trois devoirs d'exemple sont ajoutés au premier lancement.

## Installation

**Prérequis :** Flutter 3.47 ou plus récent (Dart 3.13.7 ou plus récent).
Sous Windows, il faut aussi Visual Studio avec « Développement Desktop en C++ » et le mode développeur activé.

```bash
git clone https://github.com/dylanengabou-beep/study_flow.git
cd study_flow
flutter pub get
flutter run -d windows
```

Pour créer la version Windows :

```bash
flutter build windows
```

L'exécutable se trouve dans `build/windows/x64/runner/Release/`.

## Plateforme testée

L'application est testée sur **Windows 11**. La mise en page a aussi été vérifiée en formats téléphone (360 × 640 et 412 × 915) et ordinateur (1280 × 720).

## Limites et améliorations possibles

- Les alertes s'affichent dans l'application seulement : aucune notification n'est envoyée par Windows ou par le téléphone.
- L'application n'a pas encore été testée sur un appareil Android.
- Le mode sombre et la synchronisation en ligne pourraient être ajoutés.
