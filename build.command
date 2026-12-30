#!/bin/zsh
set -eu
cd "${0:A:h}"
ciq="$HOME/Library/Application Support/Garmin/ConnectIQ"
sdk="$(cat "$ciq/current-sdk.cfg")"
target=fenix8pro47mm
key="$ciq/Meridian73.der"
if [[ ! -f "$ciq/Devices/$target/compiler.json" ]]; then
    echo 'Установи профиль fēnix 8 Pro 47/51 mm в Connect IQ SDK Manager.'
    exit 1
fi
mkdir -p bin
"$sdk/bin/monkeyc" -f monkey.jungle -d "$target" -y "$key" -o bin/MERID73.prg -w -r
if [[ "${1:-}" == simulator ]]; then
    "$sdk/bin/connectiq"
    for n in {1..30}; do
        if /usr/bin/nc -z 127.0.0.1 1234; then break; fi
        sleep 0.5
    done
    "$sdk/bin/monkeydo" bin/MERID73.prg "$target"
fi
