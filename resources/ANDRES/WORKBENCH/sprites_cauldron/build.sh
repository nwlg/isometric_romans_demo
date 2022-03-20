#!/bin/bash
rm *.asm
java -jar ../../../../tools/SpriteLocator.jar Input_SPRITES_256X256_0_info.bmp Input_SPRITES_256X256_categories.txt output_0.asm 0
java -jar ../../../../tools/SpriteLocator.jar Input_SPRITES_256X256_1_info.bmp Input_SPRITES_256X256_categories.txt output_1.asm 1

java -jar ../../../../tools/LabelGenerator.jar labels_input.txt labels_output.asm

