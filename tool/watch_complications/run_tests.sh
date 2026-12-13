#!/bin/sh
# Runs the liturgical-calendar checks for the watch complications (any machine with swiftc).
set -e
D=$(dirname "$0")/../../ios/PrayerLifeComplications
swiftc "$D/LiturgicalDay.swift" "$D/ComplicationTexts.swift" "$(dirname "$0")/main.swift" -o /tmp/pl_complication_tests
/tmp/pl_complication_tests
