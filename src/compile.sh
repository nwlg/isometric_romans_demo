#!/bin/bash
sjasm -s memory.asm
rm -f memory.lst
sjasm -s iso_bitmap_v9990_engine_MII.asm


echo "DONE!"

