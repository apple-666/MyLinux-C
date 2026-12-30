#!/usr/bin/env bash
# Build each translation unit separately, then link each standalone exercise.
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cc=(gcc -std=gnu11 -Wall -Werror -pthread -I04_文件和目录/testlib/include)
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
# Use the loopback interface only. Wait for LISTEN without consuming the one connection.
tcp=10_socket/Socket编程/TCP
"${cc[@]}" "$tcp/1_tcp_socket_server.c" -o "$work/server"
"${cc[@]}" "$tcp/0_tcp_socket_client.c" -o "$work/client"
timeout 8 "$work/server" > "$work/server.log" &
pid=$!
for attempt in {1..50}; do
  grep -Eq '0100007F:1F90 +00000000:0000 +0A' /proc/net/tcp && break
  sleep 0.05
done
kill -0 "$pid"
timeout 5 "$work/client" | grep -F 'APPLE COME ON'
wait "$pid"
"${cc[@]}" 06_进程间通信/zuoye/test.c -o "$work/string"
"$work/string" | grep -Fx 'Hello world'
