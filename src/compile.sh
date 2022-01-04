#!/bin/bash
sjasm -s memory.asm
rm -f memory.lst
sjasm -s iso_romans_demo.asm


echo "DONE!"

