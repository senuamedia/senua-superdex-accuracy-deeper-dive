#!/usr/bin/env bash
# Run 080: the I line shared by Studies 26, 27 and 28 on build P8 (docs/registration-rules.md, amendment 1):
# play_25.sh's standing parts on A (P8, every switch off), to be compared play for play with run 059's L.
P=~/work/run080; . ~/work/prep_p8.sh
play25 A P8 "suites items arm chain joints limits cloud deform grip" SDX_SWITCHES=none || exit 5
finish run080
