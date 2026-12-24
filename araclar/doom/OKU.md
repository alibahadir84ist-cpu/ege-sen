# Doom'un modeli nasıl üretiliyor

`assets/doom/doom.glb` bu betiklerle Blender 4.5'te üretildi. Oyunu oynamak için gerekmez, yalnızca modeli değiştirmek isteyen içindir.

1. Bir klasör aç ve şunları indirip içine çıkar:
   - `hbm/`: [Human Base Meshes](https://www.blender.org/download/demo-files/#assets) (Blender Studio, CC0)
   - `ual/` ve `ual2/`: [Universal Animation Library](https://opengameart.org/content/universal-animation-library) ve [2](https://opengameart.org/content/universal-animation-library-2) (Quaternius, CC0)
   - `tex/`: ambientCG dokuları Metal046A, Chainmail004, Fabric061, Leather037, Metal048A (CC0)
2. Çalıştır:

```bash
DOOM_KLASOR=/yol blender -b --factory-startup -P araclar/doom/bagla.py
```

```bash
DOOM_KLASOR=/yol blender -b --factory-startup -P araclar/doom/aktar.py
```

`bagla.py` insan vücudunu iskelete bağlar. `aktar.py` zırhı, maskeyi, tuniği, pelerini ve kapüşonu kurup `doom.glb` dosyasını yazar.
