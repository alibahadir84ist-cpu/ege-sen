#!/bin/bash
# Sabit noktalardan ekran görüntüsü alır (Linux, xvfb). Her grup ayrı ve paralel çalışır.
# Kullanım: testler/goruntu.sh <godot> <çıktı klasörü> <nokta,nokta> [nokta,nokta ...]
G=$1; O=$2; shift 2; mkdir -p "$O"
for g in "$@"; do ( export XDG_DATA_HOME=$(mktemp -d); timeout 100 xvfb-run -a "$G" --rendering-method gl_compatibility --audio-driver Dummy --resolution 1280x720 --path "$(dirname "$0")/.." res://testler/ekran.tscn -- --pencere --hemen klasor=$O noktalar=$g $EK > "$O/log_${g%%,*}.txt" 2>&1 ) & done; wait
