# awaken : résultats, au 23 décembre 2026

État : étapes 1 à 5 du [plan](PLAN.md) faites, sauf les points ⚠️ ci-dessous, à vérifier écran déverrouillé.

![Le menu sans session, puis pendant une session](menu.png)

## Vérifié sur ce Mac

L'écran était verrouillé : le menu a été ouvert par programme et les touches envoyées directement au processus. L'effet est lu dans `pmset -g assertions`.

Ces essais portent sur des variantes de test construites hors du projet, avec le même code plus de quoi ouvrir le menu et le dessiner. Ces outils jetables contiennent de l'Objective-C et du Swift, le projet non. L'app installée, elle, a seulement été lancée et laissée au repos.

| | Point | Résultat |
|---|---|---|
| ✅ | Champs, Tab et Entrée, une fois les touches arrivées à l'app | 0 j / 2 h / 5 min donne une demande de 7500 s |
| ✅ | Chiffres du haut d'un clavier AZERTY, sans Maj | Les dix touches donnent le bon chiffre, comme le pavé numérique |
| ✅ | Durée tapée puis Entrée, souris sur une autre ligne | La durée tapée l'emporte (avant : la ligne survolée) |
| ✅ | Entrée après un clic dans un champ | Démarre (avant : rien, macOS envoie alors Entrée au champ et non au menu) |
| ✅ | « Lancer au démarrage », coché puis décoché | macOS enregistre puis retire l'app |
| ✅ | Échap après avoir tapé, Entrée à zéro | Aucune demande |
| ✅ | Ajouter 1 jour | 93 899 s, toujours une seule demande |
| ✅ | Bouton « Démarrer » | Ferme le menu et démarre |
| ✅ | Flèches puis Entrée sur les lignes, « Arrêter », « Quitter » | Fonctionnent |
| ✅ | « Garder l'écran allumé » en cours de session | La demande passe de `SystemSleep` à `DisplaySleep`, réglage enregistré |
| ✅ | Fin d'une session de 1 minute, avec la vraie boucle | À 60 s : demande libérée, texte effacé, app toujours ouverte |
| ✅ | `kill -9` pendant une session | macOS retire la demande |
| ✅ | Lecture de la batterie | 80 %, branché, comme `pmset -g batt` |
| ✅ | CPU sur 10 minutes de session | 0,03 % en moyenne (objectif : moins de 0,1 %). Insomnia 0.1.0 au même moment : 41 %, défaut corrigé par son auteur en 0.2.0 |
| ✅ | Mémoire pendant cette mesure | 78 Mo, contre 249 Mo pour Insomnia |
| ✅ | Mémoire, environ 10 600 redessins | Stable à 83 Mo |
| ✅ | Après la passe UX (23/12), ancienne et nouvelle version côte à côte pendant 1 minute | CPU au repos 0,002 % et 0,001 % ; en session 0,044 % et 0,042 %. Mémoire propre au repos 14,2 et 14,6 Mo ; en session 15,9 et 16,0 Mo |
| ✅ | Après 80 ouvertures du menu | 24,6 et 24,8 Mo, stable dès la 20e ouverture ; environ 55 ms de CPU par ouverture dans les deux cas |
| ✅ | Logique et boucle | 37 tests (`blood test`) |

## À vérifier à la main

- ✅ **Le Mac reste éveillé grâce à awaken** : le 23 décembre, écran verrouillé et éteint, awaken seul à demander l'éveil de 8 h 24 à 8 h 40 (veille réglée à 1 minute, `SleepDisabled` à 0), aucune mise en veille au journal. Pas de contre-essai sans awaken.
- ✅ **Vrai clavier dans les champs** : confirmé le 23 décembre, pas besoin du plan B.
- ✅ **⌘Q menu ouvert** : confirmé le 23 décembre.
- ⚠️ **⌘S pour arrêter la session, menu ouvert.** Même mécanisme que ⌘Q, mais les touches ⌘ simulées n'atteignent pas le menu, donc pas testé.
- ⚠️ **Lancement à une vraie ouverture de session.** Le réglage est enregistré par macOS, la prochaine ouverture reste à voir.
- ⚠️ **Arrêt à 10 % de batterie en conditions réelles.** Testé seulement avec une batterie factice. La notification de macOS au branchement n'a pas pu être déclenchée non plus.
- ⚠️ **Mise en veille à la main puis réveil.** Testé seulement sur la logique. Le texte peut avoir jusqu'à une minute de retard au réveil.

## Écarts avec le plan

- **`pkg/objc` n'est pas utilisé.** `blood check` refuse ce module quand il est une dépendance externe. Les fonctions nécessaires sont déclarées dans `macos.blood`. Toujours aucun fichier Objective-C.
- **`Start` et `Extend` sont un seul événement `Add`** : il démarre une session, ou prolonge celle en cours.
- **`MenuBar.render` est coupé en `set_title` et `set_menu`**, et `view` en `title` et `menu_view`, pour ne pas refaire le menu chaque minute.
- **Pas de contrôle du fil principal au démarrage** : l'essai a montré que Blood y démarre toujours.
- **Au-delà de 30 jours au total**, un ajout est ramené à 30 jours. Le bouton l'annonce pendant la saisie, et un bip signale un ajout raccourci.
- **Batterie à 10 % ou moins :** la session s'arrête avec un bip, l'œil porte un triangle d'alerte et les départs sont désactivés dans le menu. La session ne reprend pas seule : une fois le Mac branché, l'alerte reste jusqu'à ce que tu aies ouvert le menu, qui dit « Arrêté par la batterie : relance ». macOS prévient l'app quand la batterie change ; à défaut, elle la relit chaque minute tant qu'elle est faible.

## Pièges de Blood 0.0.19

- Une structure passée par valeur à C doit être déclarée `move`, sinon C reçoit n'importe quoi, sans avertissement.
- Sans lien vers un symbole `blood_objc_try_*`, le binaire n'a pas la section `__objc_imageinfo` et macOS refuse toutes les méthodes.
- Une méthode qui peut répondre `nil` doit renvoyer `Option<Obj>`, sinon l'app s'arrête.

## Saisie

Le menu s'ouvre sur les heures. Tout ce qui est tapé est lu comme une suite, dans `typing.blood` :

| Tapé | Compris |
|---|---|
| `3` | 3 h |
| `d3`, `j3` | 3 jours |
| `h4`, `m30`, `d3h4m30` | 4 h, 30 min, 3 j 4 h 30 |
| `3h`, `3h30`, `30m`, `2j4h`, `2d4` | 3 h, 3 h 30, 30 min, 2 j 4 h, 2 j 4 h |
| `3m30` | 3 h 30 : le premier nombre est en heures, la lettre va avec le nombre qui la suit |

Le bouton répète la durée comprise. Pour corriger une durée déjà affichée, retaper `2h30` remplace les heures puis les minutes, et `4` seul ne change que les heures. Une durée tapée l'emporte sur la ligne survolée par la souris, mais Entrée lance la ligne choisie aux flèches. La durée reste alors dans les champs, ce qui permet de cocher une option au clavier ; taper autre chose repart de zéro.
