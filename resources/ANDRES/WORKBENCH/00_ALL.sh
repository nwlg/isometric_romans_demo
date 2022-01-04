#!/bin/bash
./0_clean.sh
./1_build_isometric_cube_extended.sh 
./2_build_csv2binaries.sh
./3_build_vram_data.sh

rm -f /home/bitvision/GAMES/MSX/dev/ISOMETRIC_STUDIO/DEMO_ROMANS/ISO_DEMO_ROMANS/resources/demo_romans_map_extended_Ground_isometric_cube.dat
rm -f /home/bitvision/GAMES/MSX/dev/ISOMETRIC_STUDIO/DEMO_ROMANS/ISO_DEMO_ROMANS/resources/demo_romans_map_extended_Floor.bin
rm -f /home/bitvision/GAMES/MSX/dev/ISOMETRIC_STUDIO/DEMO_ROMANS/ISO_DEMO_ROMANS/resources/floorIsoObject2VRAMMap.dat
rm -f /home/bitvision/GAMES/MSX/dev/ISOMETRIC_STUDIO/DEMO_ROMANS/ISO_DEMO_ROMANS/resources/Input_SPRITES_256X128_0.raw
rm -f /home/bitvision/GAMES/MSX/dev/ISOMETRIC_STUDIO/DEMO_ROMANS/ISO_DEMO_ROMANS/resources/demo_romans_map_extended_Ground.bin
rm -f /home/bitvision/GAMES/MSX/dev/ISOMETRIC_STUDIO/DEMO_ROMANS/ISO_DEMO_ROMANS/resources/Input_ISOTILES_256X256_VRAM_0.raw

cp demo_romans_map_extended_Ground_isometric_cube.dat /home/bitvision/GAMES/MSX/dev/ISOMETRIC_STUDIO/DEMO_ROMANS/ISO_DEMO_ROMANS/resources/demo_romans_map_extended_Ground_isometric_cube.dat
cp demo_romans_map_extended_Floor.bin /home/bitvision/GAMES/MSX/dev/ISOMETRIC_STUDIO/DEMO_ROMANS/ISO_DEMO_ROMANS/resources/demo_romans_map_extended_Floor.bin
cp floorIsoObject2VRAMMap.dat /home/bitvision/GAMES/MSX/dev/ISOMETRIC_STUDIO/DEMO_ROMANS/ISO_DEMO_ROMANS/resources/floorIsoObject2VRAMMap.dat
cp Input_SPRITES_256X128_0.raw /home/bitvision/GAMES/MSX/dev/ISOMETRIC_STUDIO/DEMO_ROMANS/ISO_DEMO_ROMANS/resources/Input_SPRITES_256X128_0.raw
cp demo_romans_map_extended_Ground.bin /home/bitvision/GAMES/MSX/dev/ISOMETRIC_STUDIO/DEMO_ROMANS/ISO_DEMO_ROMANS/resources/demo_romans_map_extended_Ground.bin
cp Input_ISOTILES_256X256_VRAM_0.raw /home/bitvision/GAMES/MSX/dev/ISOMETRIC_STUDIO/DEMO_ROMANS/ISO_DEMO_ROMANS/resources/Input_ISOTILES_256X256_VRAM_0.raw
