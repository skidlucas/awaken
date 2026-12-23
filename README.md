# awaken

Garde le Mac éveillé pendant une durée choisie, depuis la barre de menus. Écrit en [Blood](https://blood-lang.org).

<img src="menu.png" alt="Le menu sans session, puis pendant une session" width="324">

- Durées toutes prêtes, ou durée libre en jours, heures et minutes.
- Temps restant affiché dans la barre de menus. On peut ajouter du temps ou arrêter avant la fin.
- L'écran peut s'éteindre pendant la session, ou rester allumé.
- Arrêt automatique quand la batterie descend à 10 %.

awaken n'empêche pas la mise en veille quand on ferme le capot.

## Installer

Il faut un Mac Apple Silicon sous macOS 15 ou plus récent. L'app ne marche pas sur Windows ni sur Linux.

1. Installer les outils d'Apple, s'ils manquent :

   ```sh
   xcode-select --install
   ```

2. Installer Blood 0.0.19 :

   ```sh
   curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh
   sh install.sh --version 0.0.19
   ```

3. Récupérer le projet, puis construire et installer l'app :

   ```sh
   gh repo clone skidlucas/awaken
   cd awaken
   ./build-app.sh --install
   open ~/Applications/awaken.app
   ```

Un œil apparaît dans la barre de menus. Pour qu'il revienne à chaque ouverture de session, cocher « Lancer au démarrage » dans le menu.

Pour mettre à jour, faire `git pull` puis relancer `./build-app.sh --install` et `open`. L'installation ferme l'app en cours, donc arrête la session.

La version de Blood est figée dans `package.blood`, parce que le langage change encore sans garder la compatibilité.

## Utiliser

Le menu s'ouvre sur le champ des heures : taper une durée, puis Entrée.

| Taper | Donne |
|---|---|
| `3` | 3 h |
| `d3` ou `j3` | 3 jours |
| `m30` | 30 min |
| `3h30` | 3 h 30 |
| `d3h4m30` | 3 j 4 h 30 |

Une session dure 30 jours au maximum. Menu ouvert, `⌘S` l'arrête et `⌘Q` quitte l'app.

## Désinstaller

Décocher « Lancer au démarrage », quitter l'app, puis :

```sh
rm -rf ~/Applications/awaken.app ~/Library/Application\ Support/awaken
```

## Développer

```sh
export PATH="$HOME/.blood/bin:$PATH"
blood check
blood test
./build-app.sh    # construit build/awaken.app sans l'installer
```

| Fichiers | Rôle |
|---|---|
| `session`, `duration`, `typing` | Les règles : durées, saisie, batterie faible, textes du menu |
| `app`, `config` | La boucle principale et le réglage enregistré |
| `services` | Ce que l'app demande au système |
| `menu_bar`, `power`, `battery`, `login` | Les réponses de macOS à ces demandes |
| `macos` | Les fonctions de macOS appelées depuis Blood |

Un nouvel appel à macOS se déclare dans `macos.blood` et dans la liste `symbols` de `package.blood`.

Pour aller plus loin : [PLAN.md](PLAN.md) explique les choix de départ, [RESULTATS.md](RESULTATS.md) liste ce qui a été vérifié et ce qui reste à l'être.
