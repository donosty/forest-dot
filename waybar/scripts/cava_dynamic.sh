#!/bin/bash

# Archivo temporal en la memoria RAM (tmpfs) para comunicación ultra rápida
STATE_FILE="/tmp/cava_player_state"
echo "0" > "$STATE_FILE"

# 1. Proceso en segundo plano que revisa si hay reproductores abiertos
update_state() {
    while true; do
        status=$(playerctl status 2>/dev/null)
        
        # Misma lógica que tu script de player: si no hay salida o dice "No players found"
        if [[ -z "$status" || "$status" == "No players found" ]]; then
            echo "0" > "$STATE_FILE"
        else
            echo "1" > "$STATE_FILE"
        fi
        sleep 1
    done
}

# Iniciamos la revisión en segundo plano
update_state &
UPDATE_PID=$!

# Limpieza: Si Waybar se reinicia o cierra, matamos el subproceso y borramos el archivo
trap "kill $UPDATE_PID 2>/dev/null; rm -f $STATE_FILE; exit" SIGINT SIGTERM EXIT

# 2. Función para procesar Cava con reintento automático
run_cava() {
    cava -p ~/.config/cava/config_waybar 2>/dev/null | \
    sed -u 's/;//g;s/0/ /g;s/1/▂/g;s/2/▃/g;s/3/▄/g;s/4/▅/g;s/5/▆/g;s/6/▇/g;s/7/█/g' | \
    while read -r line; do
        state=$(<"$STATE_FILE")
        if [[ "$state" == "1" ]]; then
            printf '{"text":"%s"}\n' "$line"
        else
            printf '{"text":""}\n'
        fi
    done
}

# Si cava falla al inicio por Pipewire, espera y reintenta
while true; do
    run_cava
    sleep 2
done
