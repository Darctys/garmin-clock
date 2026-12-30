#!/bin/zsh
set -eu
set -o pipefail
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
mode="${1:-build}"
output=bin/MERID73.prg
compiler_flags=(-r)
if [[ "$mode" == test ]]; then
    output=bin/TEST73.prg
    compiler_flags=(-t)
fi
"$sdk/bin/monkeyc" -f monkey.jungle -d "$target" -y "$key" -o "$output" -w -l 3 "${compiler_flags[@]}"
if [[ "$mode" == simulator || "$mode" == test ]]; then
    "$sdk/bin/connectiq"
    for n in {1..30}; do
        if /usr/bin/nc -z 127.0.0.1 1234; then break; fi
        sleep 0.5
    done
    if [[ "$mode" == test ]]; then
        # SDK 9.3.1 can return 1 for both passing and failing runs.
        result=0
        "$sdk/bin/monkeydo" "$output" "$target" -t 2>&1 | tee bin/tests.log || result=$?
        (( result <= 1 )) || exit "$result"
        grep -Eq '^PASSED \(passed=[1-9][0-9]*, failed=0, errors=0\)' bin/tests.log || exit 1
    else
        "$sdk/bin/monkeydo" "$output" "$target"
    fi
fi
