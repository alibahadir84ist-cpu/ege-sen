#!/bin/bash
# Bütün testleri paralel çalıştırır ve testler/sonuc.json yazar. Kullanım: testler/hepsi.sh <godot>
G=$1; K="$(cd "$(dirname "$0")/.." && pwd)"; O=$(mktemp -d); T="test_temel test_seref test_suc test_market test_mobil test_mahalle test_kale"
for t in $T; do ( XDG_DATA_HOME=$(mktemp -d) timeout 170 "$G" --headless --fixed-fps 60 --path "$K" res://testler/$t.tscn -- $([ $t = test_mobil ] && echo --dokunmatik) > "$O/$t.txt" 2>&1 ) & done; wait
g=0; k=0
for t in $T; do s=$(grep -E '^SONUC' "$O/$t.txt"); set -- $s; [ -z "$s" ] && { echo "$t bitmedi"; k=$((k+1)); }; g=$((g+${2:-0})); k=$((k+${3:-0})); h=$(grep -c 'SCRIPT ERROR' "$O/$t.txt"); k=$((k+h)); echo "$t: ${2:-?} geçti, ${3:-?} kaldı, $h kod hatası"; grep -E '^KALDI|SCRIPT ERROR' "$O/$t.txt" | sort -u | head -40; done
echo "{\"gecen\": $g, \"kalan\": $k}" | tee "$K/testler/sonuc.json"; [ $k = 0 ]
