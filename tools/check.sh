#!/usr/bin/env bash
# Build each translation unit separately, then link each standalone exercise.
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cc=(gcc -std=gnu11 -Wall -pthread -I04_文件和目录/testlib/include)
count=0
failed=0
while IFS= read -r -d '' src; do
  ((count+=1))
  case "$src" in
    03_makefile/*|04_文件和目录/testlib/*) opts=(-c) ;;
    *) opts=() ;;
  esac
  if ! "${cc[@]}" "${opts[@]}" "$src" -o "$work/$count"; then
    printf 'FAIL %s\n' "$src"
    ((failed+=1))
  fi
done < <(find 0* 10_socket -type f -name '*.c' -print0)
printf 'Sources: %d, failed: %d\n' "$count" "$failed"
((count >= 93 && failed == 0))
"${cc[@]}" 03_makefile/*.c -o "$work/sum"
"${cc[@]}" 04_文件和目录/testlib/{app,mylib}/*.c -o "$work/math"
"$work/sum" | grep -F 'sum(10)==[45]'
"$work/math" | grep -F 'a+b==[30]'
"${cc[@]}" 05_进程控制/fork.c -o "$work/fork"
timeout 5 "$work/fork" > "$work/log"
grep -F 'father:' "$work/log"
grep -F 'child:' "$work/log"
