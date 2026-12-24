#!/bin/bash
# Sabit noktalardan ekran görüntüsü alır (Linux, xvfb). Her grup ayrı ve paralel çalışır.
# Kullanım: [MOD=forward_plus|gl_compatibility] testler/goruntu.sh <godot> <çıktı klasörü> <nokta,nokta> [nokta,nokta ...]
G=$1; O=$2; shift 2; mkdir -p "$O"; M=${MOD:-forward_plus}; B=${BOY:-1280x720}
for g in "$@"; do ( export XDG_DATA_HOME=$(mktemp -d) VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json; timeout ${SURE:-150} xvfb-run -a -s "-screen 0 ${B}x24" "$G" --rendering-method $M --audio-driver Dummy --resolution $B --path "$(dirname "$0")/.." res://testler/ekran.tscn -- --pencere --hemen klasor=$O noktalar=$g $EK > "$O/log_${g%%,*}.txt" 2>&1 ) & done; wait
