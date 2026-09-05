#!/bin/bash

BATTERY_PATH="/org/freedesktop/UPower/devices/battery_BAT0"
STATE_FILE="$HOME/.cache/battery-alert-state"

mkdir -p "$(dirname "$STATE_FILE")"

get_battery_info() {
    upower -i "$BATTERY_PATH"
}

while true; do
    INFO=$(get_battery_info)

    PERCENT=$(echo "$INFO" | awk '/percentage:/ {
        gsub("%", "", $2);
        print $2
    }')

    STATE=$(echo "$INFO" | awk '/state:/ {
        print $2
    }')

    if [[ -z "$PERCENT" ]]; then
        sleep 30
        continue
    fi

    # Si está cargando, reiniciamos el estado de las alertas.
    if [[ "$STATE" == "charging" || "$STATE" == "fully-charged" ]]; then
        rm -f "$STATE_FILE"
        sleep 30
        continue
    fi

    # Solo nos interesa cuando está descargando.
    if [[ "$STATE" == "discharging" ]]; then

        # Alerta del 10%
        if (( PERCENT <= 10 )); then
            if [[ ! -f "$STATE_FILE" ]] || ! grep -q "^10$" "$STATE_FILE"; then

                notify-send \
                    -u critical \
                    -i battery-caution \
                    "Batería crítica" \
                    "La batería está al ${PERCENT}%. Conecta el cargador."

                echo "10" > "$STATE_FILE"
            fi

        # Alerta del 20%
        elif (( PERCENT <= 20 )); then
            if [[ ! -f "$STATE_FILE" ]] || ! grep -q "^20$" "$STATE_FILE"; then

                notify-send \
                    -u normal \
                    -i battery-low \
                    "Batería baja" \
                    "La batería está al ${PERCENT}%. Considera conectar el cargador."

                echo "20" > "$STATE_FILE"
            fi
        fi
    fi

    sleep 30
done
