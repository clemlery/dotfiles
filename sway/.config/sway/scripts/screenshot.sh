#!/usr/bin/env bash
# Capture d'écran (grim + slurp), thème Crépuscule rose.
#
#   screenshot.sh area     → sélection à la souris :
#                              glisser = zone libre, clic = fenêtre entière
#   screenshot.sh output   → écran focus en entier (et lui seul)
#
# Échap pendant la sélection annule proprement : aucune capture, aucun fichier.
set -euo pipefail

# Palette Crépuscule rose — format slurp : #RRGGBBAA
SLURP_ARGS=(
    -d                # affiche les dimensions pendant la sélection
    -b '#150d2466'    # voile sur le reste de l'écran (bg, ~40 %)
    -c '#e3779eff'    # bordure de la sélection (rose = focus)
    -s '#e3779e1a'    # remplissage de la sélection (rose, ~10 %)
    -B '#b352984d'    # contour des fenêtres proposées au clic (magenta)
    -w 2              # épaisseur de bordure
)

notify() {
    notify-send -a "Capture" "$@" 2>/dev/null || printf '%s\n' "$*" >&2
}

# Rectangles "x,y wxh" des fenêtres visibles (tous écrans, flottantes incluses) :
# slurp les propose comme cibles au clic. Ne doit jamais échouer, sinon
# pipefail ferait passer une sélection valide pour une annulation.
window_rects() {
    swaymsg -t get_tree 2>/dev/null \
        | jq -r '.. | select(.pid? and .visible?) | .rect
                 | "\(.x),\(.y) \(.width)x\(.height)"' 2>/dev/null \
        || true
}

focused_output() {
    swaymsg -t get_outputs | jq -r '.[] | select(.focused) | .name'
}

# Range la capture dans ~/Images/Captures (horodatée), la copie dans le
# presse-papier et notifie avec une vignette.
deliver() {
    local shot="$1" dir file
    dir="$(xdg-user-dir PICTURES 2>/dev/null || echo "$HOME/Images")/Captures"
    mkdir -p "$dir"
    file="$dir/$(date +%Y%m%d_%Hh%Mm%Ss).png"
    mv "$shot" "$file"

    local msg="${file/#$HOME/\~}"
    if command -v wl-copy >/dev/null 2>&1; then
        wl-copy --type image/png < "$file"
        msg="$msg — copiée dans le presse-papier"
    fi
    notify -i "$file" "Capture enregistrée" "$msg"
}

# Une sélection déjà ouverte ? On n'en empile pas une deuxième.
pgrep -x slurp >/dev/null && exit 0

tmp="$(mktemp --tmpdir="${XDG_RUNTIME_DIR:-/tmp}" screenshot.XXXXXX.png)"
trap 'rm -f "$tmp"' EXIT

case "${1:-}" in
    area)
        # slurp renvoie un code ≠ 0 sur Échap / clic droit → annulation silencieuse.
        geom="$(window_rects | slurp "${SLURP_ARGS[@]}")" || exit 0
        grim -g "$geom" "$tmp"
        ;;
    output)
        grim -o "$(focused_output)" "$tmp"
        ;;
    *)
        echo "usage: $(basename "$0") <area|output>" >&2
        exit 2
        ;;
esac

deliver "$tmp"
