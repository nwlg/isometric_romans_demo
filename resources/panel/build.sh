#!/bin/bash
rm *.raw
java -jar ../../tools/BMP16ToV9990_BMode.jar P '/home/bitvision/GAMES/MSX/dev/ISOMETRIC_STUDIO/DEMO_ROMANS/ISO_DEMO_ROMANS/resources/panel/avatars_256x32.bmp' 16
java -jar ../../tools/BMP16ToV9990_BMode.jar P '/home/bitvision/GAMES/MSX/dev/ISOMETRIC_STUDIO/DEMO_ROMANS/ISO_DEMO_ROMANS/resources/panel/panel_256x60.bmp' 16
