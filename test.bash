#!/bin/bash
# SPDX-FileCopyrightText: 2026 Sora Makino
# SPDX-License-Identifier: BSD-3-Clause

ng () {
    echo "${1}行目のテストに失敗: $2" >&2
    res=1
}

res=0
err=$(mktemp) || exit 1
trap 'rm -f "$err"' EXIT

### NORMAL INPUT ###

# 通常の日付
out=$(echo "2006 10 13" | ./weekday 2>"$err")
[ "$?" = 0 ] || ng "$LINENO" "通常の日付"
[ "$out" = "金曜日" ] || ng "$LINENO" "曜日"
[ ! -s "$err" ] || ng "$LINENO" "標準エラー出力"

# 複数行の入力
out=$(printf '2000 1 1\n2024 2 29\n2026 12 23\n' | ./weekday 2>"$err")
[ "$?" = 0 ] || ng "$LINENO" "複数行"
[ "$out" = $'土曜日\n木曜日\n水曜日' ] || ng "$LINENO" "曜日の順番"
[ ! -s "$err" ] || ng "$LINENO" "複数行"

# うるう年
out=$(echo "2000 2 29" | ./weekday 2>"$err")
[ "$?" = 0 ] || ng "$LINENO" "うるう年"
[ "$out" = "火曜日" ] || ng "$LINENO" "2000年2月29日"
[ ! -s "$err" ] || ng "$LINENO" "うるう年"

# 入力なし
out=$(./weekday </dev/null 2>"$err")
[ "$?" = 0 ] || ng "$LINENO" "入力なし"
[ -z "$out" ] && [ ! -s "$err" ] || ng "$LINENO" "入力なし"

### STRANGE INPUT ###

# 不正な年月日や文字の入力
for data in "1900 2 29" "2025 2 29" "2024 4 31" "2024 13 1" \
            "2024 1 0" "0 1 1" "10000 1 1" "abc" "2024 1" "2024 1 1 1" ""; do

    out=$(echo "$data" | ./weekday 2>"$err")
    [ "$?" = 1 ] || ng "$LINENO" "終了値 [$data]"
    [ -z "$out" ] || ng "$LINENO" "標準出力 [$data]"
    [ -s "$err" ] || ng "$LINENO" "標準エラー出力 [$data]"

done

# 引数を指定した場合
out=$(./weekday abc </dev/null 2>"$err")
[ "$?" = 1 ] || ng "$LINENO" "引数"
[ -z "$out" ] && [ -s "$err" ] || ng "$LINENO" "引数のエラー出力"

[ "$res" = 0 ] && echo OK
exit "$res"
