#!/bin/bash
# SPDX-FileCopyrightText: 2026 Sora Makino
# SPDX-License-Identifier: BSD-3-Clause

set -eu
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

check() {
    local input=$1 expected=$2 status=$3 actual=0
    shift 3

    printf '%s' "$input" | ./weekday "$@" > "$tmp/out" 2> "$tmp/err" || actual=$?

    if [ "$actual" -ne "$status" ]; then
        echo "終了ステータスが違います: $input ($actual)" >&2
        exit 1
    fi

    diff -u <(printf '%s' "$expected") "$tmp/out"

    if [ "$status" -eq 0 ]; then
        [ ! -s "$tmp/err" ] || { cat "$tmp/err" >&2; exit 1; }
    else
        [ -s "$tmp/err" ] || { echo "標準エラー出力なし: $input" >&2; exit 1; }
    fi
}

### NORMAL INPUT ###

check '2006 10 13' $'金曜日\n' 0

check $'2000 1 1\n2024 2 29\n2026 12 23\n' \
      $'土曜日\n木曜日\n水曜日\n' 0

check '2000 2 29' $'火曜日\n' 0

check '' '' 0

### STRANGE INPUT ###

for bad in '1900 2 29' '2025 2 29' '2024 4 31' \
           '2024 13 1' '2024 1 0' '0 1 1' \
           '10000 1 1' 'abc' '2024 1' \
           '2024 1 1 1' $'\n'; do
    check "$bad" '' 1
done

check '' '' 1 abc

echo OK
