#!/bin/sh

java -cp ../../../tools/csv2bin Csv2bin demo_romans_iso_map_Floor.csv demo_romans_iso_map_Floor.bin
cp demo_romans_iso_map_Basement.csv demo_romans_iso_map_Basement.csv.tmp
sed -i -e 's/-1/255/g' demo_romans_iso_map_Basement.csv.tmp
java -cp ../../../tools/csv2bin Csv2bin demo_romans_iso_map_Basement.csv.tmp demo_romans_iso_map_Basement.bin
rm demo_romans_iso_map_Basement.csv.tmp
