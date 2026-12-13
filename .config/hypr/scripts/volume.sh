#!/usr/bin/env bash
# volume.sh — adjust volume/mic and show a nice progress-bar notification
# Usage: volume.sh up|down|mute|micmute

action="$1"
sink="@DEFAULT_AUDIO_SINK@"
source="@DEFAULT_AUDIO_SOURCE@"

notify_id_file="/tmp/.volume-notify-id"

get_pct() {
    wpctl get-volume "$1" | awk '{printf "%d", $2 * 100}'
}

is_muted() {
    wpctl get-volume "$1" | grep -q MUTED
}

icon_for() {
    local pct="$1" muted="$2"
    if [ "$muted" = "yes" ] || [ "$pct" -eq 0 ]; then
        echo "audio-volume-muted"
    elif [ "$pct" -lt 30 ]; then
        echo "audio-volume-low"
    elif [ "$pct" -lt 70 ]; then
        echo "audio-volume-medium"
    else
        echo "audio-volume-high"
    fi
}

send_notification() {
    local title="$1" pct="$2" icon="$3"
    local old_id=""
    [ -f "$notify_id_file" ] && old_id=$(cat "$notify_id_file")

    local id
    id=$(notify-send \
        -t 1500 \
        -h "int:value:${pct}" \
        -h "string:x-canonical-private-synchronous:volume" \
        -h "string:synchronous:volume" \
        -i "$icon" \
        -p \
        ${old_id:+-r "$old_id"} \
        "$title" "${pct}%")

    [ -n "$id" ] && echo "$id" > "$notify_id_file"
}

case "$action" in
    up)
        wpctl set-volume -l 1 "$sink" 5%+
        pct=$(get_pct "$sink")
        muted="no"; is_muted "$sink" && muted="yes"
        send_notification "Volume" "$pct" "$(icon_for "$pct" "$muted")"
        ;;
    down)
        wpctl set-volume "$sink" 5%-
        pct=$(get_pct "$sink")
        muted="no"; is_muted "$sink" && muted="yes"
        send_notification "Volume" "$pct" "$(icon_for "$pct" "$muted")"
        ;;
    mute)
        wpctl set-mute "$sink" toggle
        pct=$(get_pct "$sink")
        muted="no"; is_muted "$sink" && muted="yes"
        send_notification "Volume" "$pct" "$(icon_for "$pct" "$muted")"
        ;;
    micmute)
        wpctl set-mute "$source" toggle
        if is_muted "$source"; then
            notify-send -t 1500 -i "microphone-sensitivity-muted" -h "string:x-canonical-private-synchronous:mic" "Microphone" "Muted"
        else
            notify-send -t 1500 -i "microphone-sensitivity-high" -h "string:x-canonical-private-synchronous:mic" "Microphone" "Unmuted"
        fi
        ;;
    *)
        echo "Usage: $0 up|down|mute|micmute" >&2
        exit 1
        ;;
esac
