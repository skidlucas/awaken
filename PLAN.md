# awaken : garder le Mac éveillé pendant une durée choisie, 100 % en Blood

*Version 4 du plan : toutes les questions sont tranchées.*

## Ce qui change depuis la première version

- **Nom :** awaken, sans majuscule, dans `~/personal/awaken`, dépôt git local.
- **Tout en Blood,** sans fichier Objective-C. Voir le choix de conception n° 2.
- **Vrai menu macOS,** à la place du panneau d'Insomnia.
- **Durée libre :** trois champs, jours, heures et minutes, directement dans le menu (maquette B).
- **Ajout de temps :** les trois mêmes champs avec un bouton « Ajouter », à la place de « + 30 min » et « + 1 h ».
- **Validé :** arrêt à 10 % de batterie, lancement à l'ouverture de session plus tard, écran qui s'éteint par défaut.

## Objectif

Une petite app de barre de menus : on choisit une durée, le Mac ne se met pas en veille, on voit le temps restant, et tout revient à la normale à la fin.

- **Version 1 :** capot ouvert, sans droits admin. C'est l'usage à 90 %.
- **Version 2 :** capot fermé. Prévue dans la conception, codée seulement une fois la version 1 validée.

L'intérêt est d'apprendre Blood et d'avoir un outil à soi. Ce n'est pas un gain de CPU : le problème d'Insomnia est déjà corrigé par son auteur (PR 111, publiée avant la 0.2.0).

## Ce que fait la version 1

| Garde | Enlève |
|---|---|
| Durées toutes prêtes (30 min, 1 h, 2 h, 4 h) et durée libre en jours, heures et minutes | Mettre des apps en pause, couper le son, verrouiller l'écran |
| Icône et temps restant, mis à jour chaque minute | Partage de connexion de l'iPhone |
| Ajouter une durée libre, arrêter avant la fin | Relance des agents dans tmux |
| Laisser l'écran s'éteindre ou non | Règles pour Docker et les navigateurs |
| Arrêt automatique si la batterie est faible | Les 4 styles d'affichage et les sons |

## Le menu

```
Sans session                        Pendant une session
┌──────────────────────────────┐    ┌──────────────────────────────┐
│ [ 0 ]     [ 0 ]     [ 0 ]    │    │ Éveillé jusqu'à jeudi 18:05  │
│ jours     heures    minutes  │    │ ──────────────────────────── │
│ [         Démarrer         ] │    │ [ 0 ]     [ 0 ]     [ 0 ]    │
│ ──────────────────────────── │    │ jours     heures    minutes  │
│ 30 minutes                   │    │ [         Ajouter          ] │
│ 1 heure                      │    │ ──────────────────────────── │
│ 2 heures                     │    │ Arrêter maintenant           │
│ 4 heures                     │    │ ──────────────────────────── │
│ ──────────────────────────── │    │ ✓ Garder l'écran allumé      │
│ Garder l'écran allumé        │    │ Quitter                   ⌘Q │
│ Quitter                   ⌘Q │    └──────────────────────────────┘
└──────────────────────────────┘
```

Entrée valide les champs. Ils reviennent à 0 à chaque ouverture du menu.

## Callstack

`[Blood]` existe déjà, `[à écrire]` est à nous et en Blood, `[macOS]` est une fonction du système appelée directement depuis Blood.

### Version 1

```
awaken.main                                             [à écrire]
  objc.require_main_thread()                            [Blood, pkg/objc]
  Config.load()                                         [à écrire]
    std.sys.Fs.read_text(config.json)                   [Blood]
    std.json.decode<Config>                             [Blood]
  MenuBar.open()                                        [à écrire]
    NSApplication, sans icône dans le Dock              [macOS]
    NSStatusBar.statusItemWithLength                    [macOS]
    objc.allocate_class("AwakenTarget")                 [Blood, pkg/objc]
      ajoute la méthode pick:, appelée au clic          [à écrire]
      pick: note le numéro de la ligne ou du bouton cliqué
    DurationRow.new()                                   [à écrire]
      NSMenuItem.setView                                [macOS]
        3 NSTextField + 1 NSButton                      [macOS]
  boucle
    session.next_wake(state, now)                       [à écrire, logique pure]
      aucune session : pas de réveil prévu
      session : prochaine minute ou heure de fin
    MenuBar.next_event(next_wake)                       [à écrire]
      NSApplication.nextEventMatchingMask               [macOS]
        attend un clic ou l'échéance, sans tourner à vide
      bouton « Démarrer » ou « Ajouter »
        DurationRow.read()                              [à écrire]
        duration.to_minutes(jours, heures, minutes)     [à écrire, logique pure]
        rend Start ou Extend selon la session
    std.sys.Clock.wall()                                [Blood]
    Battery.read()                                      [à écrire]
      IOPSCopyPowerSourcesInfo                          [macOS]
    session.step(state, event, now, battery)            [à écrire, logique pure]
      rend la liste des actions à faire
    apply(actions)                                      [à écrire]
      Power.hold(seconds, keep_screen)                  [à écrire]
        IOPMAssertionCreateWithDescription + échéance   [macOS]
      Power.extend(hold, seconds)                       [à écrire]
        IOPMAssertionSetProperty, nouvelle échéance     [macOS]
      Power.release(hold)                               [à écrire]
        IOPMAssertionRelease                            [macOS]
      Config.save()                                     [à écrire]
    MenuBar.render(session.view(state, now))            [à écrire]
      ne redessine que si le texte ou le menu a changé
```

### Version 2 (capot fermé), pour mémoire

```
session.step(Start { lid: true })
  LidPower.hold(until)                                  [à écrire]
    Journal.write(until, pid)       avant tout changement
    sudo -n pmset -a disablesleep 1                     [macOS]
  LidPower.release()
    sudo -n pmset -a disablesleep 0                     [macOS]
    Journal.clear()

launchd, chaque minute
  awaken-garde                                          [à écrire]
    Journal.read()
    échéance passée, app plantée ou batterie faible
      sudo -n pmset -a disablesleep 0                   [macOS]
      Journal.clear()
```

## Contrats

Signatures indicatives, à ajuster avec `blood check`.

```blood
// session.blood : logique pure, testable sans Mac
pub enum Event {
    Start { minutes: u32 },
    Extend { minutes: u32 },
    Stop,
    ToggleScreen,
    Tick,
    Quit,
}

pub enum Action {
    Hold { seconds: u64, keep_screen: bool },
    ExtendHold { seconds: u64 },      // temps restant total, pas le temps ajouté
    Release,
    SaveConfig,
    Exit,
}

pub fn step(mut s: State, ev: Event, now: std.time.Timestamp, battery: Battery) -> Vec<Action>
pub fn next_wake(s: State, now: std.time.Timestamp) -> Option<std.time.Duration>
pub fn view(s: State, now: std.time.Timestamp) -> View   // titre, icône, lignes du menu

// duration.blood : logique pure
pub fn to_minutes(days: u32, hours: u32, minutes: u32) -> u32 fails { DurationError }   // refuse 0 et plus de 30 jours
pub fn label(remaining: std.time.Duration) -> str                      // « 45 min », « 3 h 20 », « 2 j 4 h »

// Les trois accès au système : une version réelle, une version factice pour les tests
pub service Power {
    fn hold(seconds: u64, keep_screen: bool) -> Hold fails { PowerError };
    fn extend(h: Hold, seconds: u64) fails { PowerError };
    fn release(h: Hold) fails { PowerError };
}

pub service BatteryHost {
    fn read() -> Battery;            // pourcentage, sur batterie ou branché
}

pub service MenuBar {
    fn open() fails { BarError };
    fn render(v: View);
    fn next_event(timeout: Option<std.time.Duration>) -> Event; // lit aussi les trois champs
}
```

## Choix de conception

1. **Un menu macOS classique, sans le module graphique de Blood (`pkg/ui`).** Insomnia ouvre un panneau ; ici on aurait un vrai menu, comme le Wi-Fi ou le son. Pas de fenêtre GPU ouverte en permanence, et tout le menu fonctionne au clavier.
2. **Tout en Blood, sans fichier Objective-C.** La première version du plan l'écartait à tort. Blood sait appeler une méthode macOS avec une simple déclaration (`@objc("setTitle:") fn set_title(...)`), et `pkg/objc` sait créer la classe qui reçoit les clics. La veille et la batterie passent par des fonctions C ordinaires. Et le but est d'apprendre Blood.
   - **Le prix :** Blood ne vérifie pas que nos déclarations correspondent aux vraies méthodes de macOS. Une erreur de type fait planter l'app au lieu d'être signalée à la compilation. On garde donc toutes ces déclarations dans un seul fichier, `macos.blood`.
   - **Plan B :** un petit fichier Objective-C, uniquement pour ce qui bloquerait, et seulement après t'en avoir parlé.
3. **Demander l'éveil directement à macOS plutôt que lancer `caffeinate`.** Pas de processus en plus, et deux sécurités : macOS annule la demande si l'app s'arrête, et elle expire seule à l'heure de fin.
4. **L'heure de fin est une heure réelle, pas un compteur.** Si le Mac est mis en veille à la main, le temps restant est juste au réveil.
5. **Pour ajouter du temps, on repousse l'échéance de la demande en cours** au lieu d'en créer une deuxième. C'est ce que fait Insomnia : plus court, et il n'y a jamais de trou.
6. **La même ligne de trois champs sert à démarrer et à ajouter du temps.** Seul le bouton change. Le temps restant ne peut pas dépasser 30 jours au total, pour éviter une faute de frappe. Il s'affiche en `2 j 4 h` au-delà d'une journée.
   - **Plan B :** si la saisie au clavier marche mal dans le menu, les mêmes champs passent dans une petite fenêtre (maquette A).

## Performance

- **Sans session :** aucun réveil programmé, donc 0 % de CPU attendu.
- **Avec session :** un réveil par minute, une lecture de la batterie, un redessin si le texte change. Aucune animation : c'est ce qui coûtait 46 % d'un cœur à Insomnia.
- **Objectif :** moins de 0,1 % de CPU en moyenne sur 10 minutes de session. La documentation d'Insomnia annonce 0,85 % depuis son correctif.

## Étapes

1. **Essai qui décide de la suite, 100 % en Blood.** Installer Blood sur le Mac (dans `~/.blood`), compiler un programme minimal, vérifier qu'il tourne sur le fil principal, puis afficher une icône dont le texte change et un menu qui réagit au clic, avec un champ où on peut taper au clavier. Je m'arrête là pour te montrer le résultat, que ça marche ou que ça bloque.
2. **Logique de session**, avec ses tests : début, ajout de temps, fin, batterie faible, réveil après une veille manuelle, conversion et affichage des durées.
3. **Accès au système :** menu, éveil, batterie.
4. **Assemblage en `.app`** avec un petit script, car je n'ai pas trouvé d'outil pour ça dans Blood. Signature locale, installation dans `~/Applications`.
5. **Vérifications sur le Mac**, sans session Insomnia active. À arrêter avant : en ce moment `SleepDisabled` vaut 1, donc le Mac ne se mettrait en veille dans aucun cas.
   - `pmset -g assertions` montre la demande pendant la session, et plus après ;
   - même chose après un `kill -9` de l'app ;
   - l'option écran change bien le type de demande ;
   - CPU et mémoire comparés à Insomnia sur 10 minutes.
6. **Décision :** remplacer Insomnia ou non, puis lancer la version 2.

## Risques

- ⚠️ **Rien n'a encore été compilé avec Blood**, ni sur le PC ni sur le Mac. L'étape 1 est là pour ça.
- ⚠️ **Aucun exemple de menu macOS écrit en Blood pur.** Dans le dépôt de Blood, je n'ai vu ces appels directs que sur des objets de base, dans les tests de `pkg/objc` ; sa propre interface utilise des fichiers Objective-C. Le compilateur accepte les types dont on a besoin d'après ses sources, mais seul l'essai de l'étape 1 le prouvera.
- ⚠️ **Taper dans un champ placé dans un menu est parfois capricieux sur macOS.** Testé à l'étape 1, avec la petite fenêtre comme solution de repli.
- ⚠️ **Blood change souvent** (v0.0.19, sans compatibilité promise). On fixe la version utilisée.
- ⚠️ **À vérifier à l'étape 1 :** que le programme Blood démarre bien sur le fil principal, obligatoire pour l'interface macOS.
- ⚠️ **Version 2 :** un Mac fermé qui reste éveillé peut chauffer dans un sac. Il faut un mot de passe admin à l'installation, une règle limitée à deux commandes exactes, et le programme de garde. Insomnia et awaken ne doivent pas gérer ce réglage en même temps.

## Questions / choix à trancher

Aucune question ouverte. Dernière réponse : « + 30 min » et « + 1 h » sont retirés, les trois champs suffisent.
