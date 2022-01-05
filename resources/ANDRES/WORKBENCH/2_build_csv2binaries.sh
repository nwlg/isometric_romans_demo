#!/bin/sh

java -cp ../../../tools/csv2bin Csv2bin demo_romans_map_extended_Floor.csv demo_romans_map_extended_Floor.bin
cp demo_romans_map_extended_Ground.csv demo_romans_map_extended_Ground.csv.tmp
sed -i -e 's/-1/255/g' demo_romans_map_extended_Ground.csv.tmp
java -cp ../../../tools/csv2bin Csv2bin demo_romans_map_extended_Ground.csv.tmp demo_romans_map_extended_Ground.bin
rm demo_romans_map_extended_Ground.csv.tmp

java -cp ../../../tools/csv2bin Csv2bin demo_romans_map_extended_2_Floor.csv demo_romans_map_extended_2_Floor.bin
cp demo_romans_map_extended_2_Ground.csv demo_romans_map_extended_2_Ground.csv.tmp
sed -i -e 's/-1/255/g' demo_romans_map_extended_2_Ground.csv.tmp
java -cp ../../../tools/csv2bin Csv2bin demo_romans_map_extended_2_Ground.csv.tmp demo_romans_map_extended_2_Ground.bin
rm demo_romans_map_extended_2_Ground.csv.tmp
