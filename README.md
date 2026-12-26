# MH Wilds QP

Outil communautaire pour créer, partager et découvrir des quêtes personnalisées pour Monster Hunter Wilds.

- **[Accès création de quêtes](https://cila.camelia-studio.org/mh-wilds-qp/)**
- **[Accès hub communautaire](https://cila.camelia-studio.org/mh-wilds-qp//partage)**

---

## Prérequis

Le mod **[Custom Quest Loader](https://www.nexusmods.com/monsterhunterwilds/mods/1096)** de kassent est indispensable pour utiliser les quêtes en jeu.

---

## Composants

### Générateur de quêtes (`/`)
Interface web pour créer des quêtes personnalisées : choix des monstres, récompenses, paramètres, export ZIP.

![capturegenerateur](https://concepts.esenjin.xyz/cyla/fichiers/69b1ba6f86d0b_1773255279.png)

### Hub communautaire (`/partage/`)
Plateforme pour soumettre et parcourir les quêtes partagées par la communauté. Les soumissions sont vérifiées automatiquement puis validées par un modérateur avant publication.

![capturehub](https://concepts.esenjin.xyz/cyla/fichiers/69b1ba6f93e0b_1773255279.png)

---

## Structure du projet

```
mh-wilds-qp/
├── index.html              # Générateur de quêtes
├── assets/js/              # Logique JS (app, data, ui, monsters, rewards, quest)
├── datas/
│   ├── enemies.json        # Base de données des monstres
│   ├── items.json          # Base de données des objets
│   └── reward_list.json    # Modèles de récompenses
└── partage/
    ├── index.php           # Hub communautaire + interface admin
    ├── soumettre.php       # Page de soumission
    ├── api.php             # Endpoints AJAX
    ├── config.php          # Configuration principale du site
    └── base/
        ├── quest_<id>_<pseudo>.zip   # Quêtes validées
        └── attente/                  # Quêtes en attente de modération
```

---

## Installation rapide

Voir [le wiki](https://git.crystalyx.net/camelia-studio/MW-Wilds-QP/wiki/) pour le guide complet, ainsi que la FAQ.

---

## Publier une version

1. Mettre à jour `APP_VERSION` et `APP_VERSION_NAME` dans `partage/config.php`, sur `master`.
2. Pousser un tag du même numéro (`X.Y.Z`).

La CI crée la release, y attache le ZIP du site, puis l'envoie par FTP. Les workflows viennent de [ci-common](https://git.crystalyx.net/camelia-studio/ci-common), sauf l'envoi (`.gitea/scripts/deploy.sh`), qui préserve les données de `partage/`.

- **Secrets du dépôt** : `HOST`, `USERNAME` et `PASSWORD` (accès FTP).
- **Variable `DEPLOY_MODE`** : `deploy` pour mettre en ligne à chaque tag. Sans elle, l'envoi est un passage à blanc qui ne modifie rien.
- **Notes de release** : générées à partir des commits au format Conventional Commits (`feat: …`, `fix: …`). Les autres commits n'y figurent pas ; titre et notes restent modifiables à la main.
- **Revenir en arrière** : lancer le workflow *Deploy* avec le tag d'une release précédente créée par cette CI.
- **Fichier retiré du projet** : le supprimer aussi à la main sur le serveur, la CI n'y supprime rien.

---

## Crédits

- **kassent** — mod [Custom Quest Loader](https://www.nexusmods.com/monsterhunterwilds/mods/1096) et données [mhwilds_datas](https://github.com/kassent/mhwilds_data)
- Basé sur [WildCustomQuest](https://github.com/Farad77/WildCustomQuest) de Farad77
- Développé avec l'aide de [Claude.ai](https://claude.ai).

---

*Outil non officiel, non affilié à CAPCOM©.*
