# Dotfiles — Ricing sway « Crépuscule rose »

Ce repo contient mes configurations Linux. Objectif : un environnement de bureau
cohérent, versionné et reproductible, sur le thème d'un coucher de soleil synthwave
(violet profond → magenta → rose, lune crème, accents bleu-ardoise).

## Machine & environnement

- **Distro** : Fedora (Linux)
- **Matériel** : Acer Nitro AN515-58, Intel UHD + RTX 4060 (dual-GPU Optimus)
- **Session** : Wayland + **sway** (window manager tiling)
- **Terminal** : ghostty
- **Lanceur** : rofi (`rofi -show drun`, thème Crépuscule rose avec icônes Papirus)
- **Audio** : pactl (PipeWire)
- **Rétroéclairage** : brightnessctl
- **Captures** : grim + slurp via `sway/scripts/screenshot.sh` — `Print` = zone
  (glisser) ou fenêtre (clic), `Shift+Print` = écran focus ; Échap annule
- **Écrans** : nwg-displays (GUI, `$mod+p`) + kanshi (profils à chaud)
- **Bluetooth** : blueman-manager (`$mod+Shift+b`)
- **Fond d'écran** : swww (daemon) — sélecteur par output via rofi (`$mod+Shift+w`)

## Conventions sway

- Touche modificatrice `$mod` = **Super** (Mod4)
- Navigation façon Vim : `h` / `j` / `k` / `l` = gauche / bas / haut / droite
- Config potentiellement éclatée en plusieurs fichiers via `include`

## Palette (thème « Crépuscule rose »)

À appliquer de manière cohérente sur tous les composants (sway, waybar, ghostty,
mako, swaylock, gtk…).

| Rôle              | Hex       |
|-------------------|-----------|
| bg (fond)         | `#150d24` |
| bg-alt            | `#1e1233` |
| surface           | `#2d2872` |
| muted (bordures)  | `#4b3a8c` |
| slate             | `#323169` |
| mauve             | `#7e4ca0` |
| magenta           | `#b35298` |
| rose (focus)      | `#e3779e` |
| peach (lune)      | `#efaaa2` |
| lilac (texte dim) | `#c9add1` |
| fg (texte)        | `#ece4f2` |

**Règle d'accent** : `rose` (#e3779e) pour le focus / la fenêtre active et les
éléments interactifs ; `peach` pour les accents chauds ponctuels (batterie pleine,
notifications positives) ; `slate`/`mauve` pour le froid.

## Gestion du repo (IMPORTANT)

- Les configs vivent dans CE repo, sous `~/Documents/dotfiles/`.
- Elles sont liées vers `~/.config/` par **symlinks via GNU Stow**.
  Structure attendue : `dotfiles/<appli>/.config/<appli>/...`
- Ne JAMAIS supprimer un fichier de config original sans avoir vérifié que le
  symlink est en place et fonctionnel.
- Stow crée des symlinks de **répertoire** (ex : `~/.config/rofi → dotfiles/rofi/.config/rofi`) :
  un `rm` dans `~/.config/<appli>/` supprime les fichiers du dotfiles lui-même.

## Règles de sécurité (à respecter strictement)

- **Ne jamais lancer `swaymsg reload` ni `swaymsg exit` sans me demander.**
- **Ne jamais déplacer/supprimer une config sans créer le symlink de remplacement
  dans la foulée**, pour ne pas casser la session en cours.
- Avant toute opération risquée sur `~/.config`, faire un `git add -A && git commit`
  pour avoir un point de retour.
- Travailler **un composant à la fois** ; me laisser valider entre chaque étape.
- Pour tester une config sway : proposer la commande, mais me laisser l'exécuter.
- Tenir compte du dual-GPU Optimus : ne pas supposer de réglages GPU génériques.

## Waybar — modules et organisation

La barre est découpée en 3 fichiers :
- `config.jsonc` — layout global + positions des modules
- `modules.jsonc` — config des modules généraux (spotify, appmenu, workspaces, réseau, audio, horloge)
- `hardware.jsonc` — config des modules hardware (cpu, temp, batterie) regroupés dans `group/hardware`

### Modules actifs

| Position | Module | Rôle |
|----------|--------|------|
| Gauche | `custom/appmenu` | Bouton power menu (`power_menu.py`) |
| Gauche | `custom/spotify` | Lecteur Spotify : cover art (bg-image CSS), titre, artiste, visualizer ASCII ; nécessite `spotify_credentials` |
| Centre | `sway/workspaces` | Workspaces sway (clic pour activer) ; actif = pastille `rose`, visible ailleurs = chiffre `rose`, urgent = pastille `peach` |
| Droite | `group/hardware` | Groupe regroupant CPU + température + batterie |
| Droite | `network` | Wi-Fi / Ethernet avec tooltip détaillé ; clic → nmtui |
| Droite | `wireplumber` | Volume audio PipeWire ; clic → alsamixer |
| Droite | `clock` | Heure + date ; tooltip calendrier avec aujourd'hui en `rose` |

### Module `custom/spotify`

- Script : `scripts/spotify.sh` (Spotify Web API, OAuth refresh token)
- Credentials : `spotify_credentials` (non versionné — `SPOTIFY_CLIENT_ID`, `SPOTIFY_CLIENT_SECRET`, `SPOTIFY_REFRESH_TOKEN`)
- Cover art : téléchargée dans `/tmp/waybar_spotify_cover.png` ; affichée via `background-image` CSS ; le script touche `style.css` au changement de pochette pour déclencher `reload_style_on_change`
- Script d'auth OAuth : `scripts/spotify_auth.sh`

### Rechargement waybar

- `exec_always pkill -x waybar; sleep 0.3; waybar` dans `sway/conf.d/autostart/autostart.conf`
- Ainsi `swaymsg reload` redémarre automatiquement waybar avec la nouvelle config

## Wallpaper — sélecteur par output (swww)

Fond d'écran géré par **swww** (pas swaybg : la ligne `output * bg …` a été
retirée de `sway/config` pour ne pas doubler swww sur le layer background).

### Composants

| Élément | Chemin | Rôle |
|---------|--------|------|
| Picker | `sway/scripts/wallpaper-picker.sh` | Détecte l'output focus (`swaymsg -t get_outputs` → `.focused`), ouvre rofi avec vignettes de `~/Images/Backgrounds` (protocole icône `\0icon\x1f<chemin>`), applique via `swww img --outputs <name>` sur ce seul écran, puis persiste l'état |
| Restore | `sway/scripts/wallpaper-restore.sh` | Au démarrage de session : attend le daemon, rejoue l'état par output ; fond par défaut si état vide |
| Thème rofi | `rofi/wallpaper.rasi` | Grille 4×3 de vignettes, palette Crépuscule rose (focus `rose`) |

### Persistance

- État dans `~/.local/state/sway-wallpaper/state` : une ligne `output<TAB>chemin`
  par écran (**hors-repo**, non versionné — spécifique à la machine).
- Le picker remplace la ligne de l'output focus en **préservant celles des autres**.

### Déclenchement & autostart

- Keybind : `bindsym $mod+Shift+w exec ~/.config/sway/scripts/wallpaper-picker.sh`
- Autostart : `exec swww-daemon` + `exec …/wallpaper-restore.sh` dans
  `conf.d/autostart/autostart.conf`.
- ⚠️ Ce sont des `exec` (pas `exec_always`) : ils ne tournent qu'au **démarrage**
  de sway, pas sur un `reload` (volontaire — ne pas rejouer la restauration à
  chaque reload). Le picker relance le daemon lui-même s'il est absent.

## Écrans & Bluetooth — panneaux de réglages

Lanceur commun : `sway/scripts/settings-panel.sh <displays|bluetooth>` — vérifie
la présence du binaire (et du service `bluetooth`) et prévient via mako au lieu
d'échouer en silence.

| Raccourci | Outil | Paquet |
|-----------|-------|--------|
| `$mod+p` | `nwg-displays` | `nwg-displays` |
| `$mod+Shift+b` | `blueman-manager` | `blueman` |

### Disposition des écrans (fichiers générés)

nwg-displays écrit **deux fichiers versionnés** qu'il ne faut JAMAIS éditer à la
main (« Apply » les écrase) :

- `sway/.config/sway/outputs` — `include` depuis `sway/config`, appliqué au
  démarrage et à chaque `reload`.
- `kanshi/.config/kanshi/config` — rejoué à chaud par le daemon `kanshi`
  (`exec kanshi` dans `conf.d/autostart`) au branchement/débranchement.

Les deux décrivent la même disposition, ils ne se contredisent donc pas.
`kanshi` est désormais **stowé normalement** (`kanshi/.config/kanshi/config`) et
présent dans `STOW_PACKAGES` de `install.sh`.

## Workflow attendu

1. Tu proposes une modification ciblée.
2. Je l'applique / je reload moi-même et je te dis ce qui cloche visuellement
   (tu ne vois pas mon écran : je suis tes yeux).
3. On itère.