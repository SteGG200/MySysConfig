#!/usr/bin/env bash
# rofi-cliphist.sh - rofi script mode for cliphist (add it to rofi's modi)
#
# rofi calls this to list entries, and again when one is chosen. On choice it
# copies and pastes in the background so that rofi can close right away.
#
# Needs: rofi, cliphist, wl-clipboard, wtype, jq, file

# Window classes (lowercase, regex) that need special handling
TERMINALS='^(kitty|alacritty|foot|footclient|org\.wezfurlong\.wezterm|com\.mitchellh\.ghostty|org\.kde\.konsole|xterm)$'
FILE_MANAGERS='^(thunar|org\.gnome\.nautilus|org\.kde\.dolphin|nemo|pcmanfm|pcmanfm-qt)$'

# ---------- list ----------
list_entries() {
    printf '\0prompt\x1fClipboard\n'
    printf '\0no-custom\x1ftrue\n'

    local id preview
    cliphist list | while IFS=$'\t' read -r id preview; do
        printf '%s\0info\x1f%s\n' "$preview" "$id"
    done
}

# ---------- helpers ----------
# Turn "/path/a b" or "file:///..." lines into a URI list.
# Fails if any line is not an existing path or a file URI.
to_uri_list() {
    local line found=1
    while IFS= read -r line || [[ -n $line ]]; do
        line=${line%$'\r'}
        [[ -z $line ]] && continue
        if [[ $line == file://* ]]; then
            printf '%s\r\n' "$line"
        elif [[ $line == /* && -e $line ]]; then
            jq -rn --arg p "$line" \
                '"file://" + ($p | split("/") | map(@uri) | join("/")) + "\r"'
        else
            return 1
        fi
        found=0
    done
    return $found
}

# decode <id>
decode() { printf '%s\t' "$1" | cliphist decode; }

# copy_entry <id> <window class>
copy_entry() {
    local mime uris
    mime=$(decode "$1" | file --brief --mime-type -)

    if [[ $mime == image/* ]]; then
        decode "$1" | wl-copy --type "$mime"
    elif [[ $2 =~ $FILE_MANAGERS ]] && uris=$(decode "$1" | to_uri_list); then
        printf '%s\n' "$uris" | wl-copy --type text/uri-list
    else
        decode "$1" | wl-copy
    fi
}

# send_paste <window class>
send_paste() {
    # Terminals use Ctrl+Shift+V for text. For images, send Ctrl+V so that
    # terminal programs that read the clipboard themselves can get it.
    if [[ $1 =~ $TERMINALS && $(wl-paste --list-types) != *image/* ]]; then
        wtype -M ctrl -M shift -k v -m shift -m ctrl
    else
        wtype -M ctrl -k v -m ctrl
    fi
}

# paste_entry <id>
paste_entry() {
    local class
    class=$(hyprctl activewindow -j | jq -r '.class // empty')
    class=${class,,}
    copy_entry "$1" "$class" && send_paste "$class"
}

# ---------- entry point ----------
case ${ROFI_RETV-0} in
    0) list_entries ;;
    # All streams must be redirected, or rofi stays open waiting for output
    1) paste_entry "$ROFI_INFO" </dev/null >/dev/null 2>&1 & ;;
esac
