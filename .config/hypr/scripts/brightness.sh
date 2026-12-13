#!/usr/bin/env bash
# brightness.sh — adjust brightness and show a nice progress-bar notification
# Usage: brightness.sh up|down

action="$1"
notify_id_file="/tmp/.brightness-notify-id"

get_pct() {
    brightnessctl -m | awk -F, '{gsub("%","",$4); print $4}'
}

icon_for() {
    local pct="$1"
    if [ "$pct" -lt 30 ]; then
        echo "display-brightness-low"
    elif [ "$pct" -lt 70 ]; then
        echo "display-brightness-medium"
    else
        echo "display-brightness-high"
    fi
}

send_notification() {
    local pct="$1" icon="$2"
    local old_id=""
    [ -f "$notify_id_file" ] && old_id=$(cat "$notify_id_file")

    local id
    id=$(notify-send \
        -t 1500 \
        -h "int:value:${pct}" \
        -h "string:x-canonical-private-synchronous:brightness" \
        -h "string:synchronous:brightness" \
        -i "$icon" \
        -p \
        ${old_id:+-r "$old_id"} \
        "Brightness" "${pct}%")

    [ -n "$id" ] && echo "$id" > "$notify_id_file"
}

case "$action" in
    up)   brightnessctl -e4 -n2 set 5%+ ;;
    down) brightnessctl -e4 -n2 set 5%- ;;
    *)
        echo "Usage: $0 up|down" >&2
        exit 1
        ;;
esac

pct=$(get_pct)
send_notification "$pct" "$(icon_for "$pct")"
