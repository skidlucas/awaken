# awaken : résultats de la nuit du 22 décembre 2026

État : étapes 1 à 5 du [plan](PLAN.md) faites, sauf les points ⚠️ ci-dessous, à vérifier écran déverrouillé.

![Le menu sans session, puis pendant une session](menu.png)

## Vérifié sur ce Mac

L'écran était verrouillé : le menu a été ouvert par programme et les touches envoyées directement au processus. L'effet est lu dans `pmset -g assertions`.

Ces essais portent sur des variantes de test construites hors du projet, avec le même code plus de quoi ouvrir le menu et le dessiner. Ces outils jetables contiennent de l'Objective-C et du Swift, le projet non. L'app installée, elle, a seulement été lancée et laissée au repos.

| | Point | Résultat |
|---|---|---|
| ✅ | Champs, Tab et Entrée, une fois les touches arrivées à l'app | 0 j / 2 h / 5 min donne une demande de 7500 s |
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
| ✅ | Logique et boucle | 22 tests (`blood test`) |

## À vérifier à la main

- ⚠️ **Le Mac reste vraiment éveillé grâce à awaken.** `SleepDisabled` vaut 1 à cause d'Insomnia : le Mac ne dormirait dans aucun cas.
- ⚠️ **Vrai clic sur l'icône, puis vraies touches et Entrée.** C'est la question de l'étape 1 et elle reste ouverte : rien ne prouve encore que le clavier arrive aux champs quand une autre app est au premier plan. Sinon, plan B : les mêmes champs dans une petite fenêtre.
- ⚠️ **⌘Q menu ouvert.** Le raccourci simulé est ignoré, mais une app Swift témoin l'ignore aussi : le test ne permet pas de conclure.
- ⚠️ **Arrêt à 10 % de batterie en conditions réelles.** Testé seulement avec une batterie factice.
- ⚠️ **Mise en veille à la main puis réveil.** Testé seulement sur la logique. Le texte peut avoir jusqu'à une minute de retard au réveil.

## Écarts avec le plan

- **`pkg/objc` n'est pas utilisé.** `blood check` refuse ce module quand il est une dépendance externe. Les fonctions nécessaires sont déclarées dans `macos.blood`. Toujours aucun fichier Objective-C.
- **`Start` et `Extend` sont un seul événement `Add`** : il démarre une session, ou prolonge celle en cours.
- **`MenuBar.render` est coupé en `set_title` et `set_menu`**, et `view` en `title` et `menu_view`, pour ne pas refaire le menu chaque minute.
- **Pas de contrôle du fil principal au démarrage** : l'essai a montré que Blood y démarre toujours.
- **Au-delà de 30 jours au total**, un ajout est ramené à 30 jours sans message.
- **Ajouts :** une ligne grisée « Batterie trop faible » quand la batterie arrête ou refuse une session, et un bip si la durée est nulle ou dépasse 30 jours.

## Pièges de Blood 0.0.19

- Une structure passée par valeur à C doit être déclarée `move`, sinon C reçoit n'importe quoi, sans avertissement.
- Sans lien vers un symbole `blood_objc_try_*`, le binaire n'a pas la section `__objc_imageinfo` et macOS refuse toutes les méthodes.
- Une méthode qui peut répondre `nil` doit renvoyer `Option<Obj>`, sinon l'app s'arrête.

## Défauts connus

- ❌ **Clavier AZERTY sans Maj : les chiffres du haut donnent « é », « " »… et comptent pour 0.** Avec Maj ou le pavé numérique, ça marche. Correction possible : traduire ces touches en chiffres dans les champs.
- Case « écran allumé » cochée pendant une session : 14 points de vide à droite des champs.
